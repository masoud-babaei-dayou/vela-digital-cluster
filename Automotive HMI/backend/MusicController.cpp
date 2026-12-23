#include "MusicController.h"
#include <QAudioBuffer>
#include <QBuffer>
#include <QFileInfo>
#include <QImage>
#include <QMediaMetaData>
#include <QRandomGenerator>
#include <QSettings>
#include <QJsonDocument>
#include <algorithm>
#include <cmath>

MusicController::MusicController(QObject *parent) : QObject(parent)
{
    addTrack("Neon Horizon", "Aura & Rhythm", "Velocity Dreams", QUrl("qrc:/audio/neon-horizon.wav"), 35, 0);
    addTrack("Midnight Drive", "Nightcallers", "City Lights", QUrl("qrc:/audio/midnight-drive.wav"), 24, 1);
    addTrack("After Hours", "Synthwave Sunset", "Nightfall", QUrl("qrc:/audio/after-hours.wav"), 28, 2);
    addTrack("Sunset Boulevard", "Retro Pulse", "Golden Hour", QUrl("qrc:/audio/sunset-boulevard.wav"), 26, 3);
    addTrack("Chasing Lights", "Coastal Drive", "Pacific", QUrl("qrc:/audio/chasing-lights.wav"), 17, 4);
    m_order = {0, 1, 2, 3, 4};
    m_originalOrder = m_order;

    addTrack("Groove Salad", "SomaFM", "Ambient grooves", QUrl("https://ice2.somafm.com/groovesalad-128-mp3"), 0, 2);
    addTrack("Drone Zone", "SomaFM", "Atmospheric ambient", QUrl("https://ice2.somafm.com/dronezone-128-mp3"), 0, 4);
    addTrack("DEF CON Radio", "SomaFM", "Electronic", QUrl("https://ice2.somafm.com/defcon-128-mp3"), 0, 1);

    m_audio.setVolume(0.45f);
    m_player.setAudioOutput(&m_audio);
    m_player.setAudioBufferOutput(&m_meter);
    m_timer.start();
    connect(&m_meter, &QAudioBufferOutput::audioBufferReceived, this, &MusicController::readLevel);
    connect(&m_player, &QMediaPlayer::metaDataChanged, this, &MusicController::readMetadata);
    connect(&m_player, &QMediaPlayer::durationChanged, this, &MusicController::readMetadata);
    connect(&m_player, &QMediaPlayer::errorOccurred, this, [this] {
        m_error = current()["radio"].toBool() ? "Station unavailable. Try another station."
                                             : "Cannot play this file. Choose another track.";
        emit currentChanged();
    });
    connect(&m_player, &QMediaPlayer::mediaStatusChanged, this, [this](QMediaPlayer::MediaStatus status) {
        if (status != QMediaPlayer::EndOfMedia || m_player.mediaStatus() != status || current()["radio"].toBool())
            return;
        if (m_repeat)
            start();
        else if (m_index + 1 < m_order.size())
            next();
    }, Qt::QueuedConnection);
    m_player.setSource(current()["url"].toUrl());
}

void MusicController::restoreLibrary()
{
    QSettings settings("Vela", "Media");
    // Preserve the original file order so playlist IDs stay stable after a restart.
    for (const QString &path : settings.value("files").toStringList())
        addTrack(QFileInfo(path).completeBaseName(), "Local file", "", QUrl::fromLocalFile(path), 0, 0);

    for (const QVariant &id : settings.value("favorites").toList())
        toggleFavorite(id.toInt());
    m_playlists = QJsonDocument::fromJson(settings.value("playlists").toByteArray()).toVariant().toList();
    connect(this, &MusicController::libraryEdited, this, &MusicController::saveLibrary);
}

void MusicController::saveLibrary()
{
    QStringList files;
    QVariantList favorites;
    for (const auto &item : m_tracks) {
        const auto track = item.toMap();
        const auto url = track["url"].toUrl();
        if (url.isLocalFile())
            files.append(url.toLocalFile());
        if (track["favorite"].toBool())
            favorites.append(track["id"]);
    }
    QSettings settings("Vela", "Media");
    settings.setValue("files", files);
    settings.setValue("favorites", favorites);
    settings.setValue("playlists", QJsonDocument::fromVariant(m_playlists).toJson(QJsonDocument::Compact));
}

void MusicController::createPlaylist(const QString &name, const QList<int> &ids)
{
    if (ids.isEmpty() || name.trimmed().isEmpty())
        return;
    QVariantList tracks;
    for (int id : ids) {
        if (id < 0 || id >= m_tracks.size())
            return;
        tracks.append(id);
    }
    m_playlists.prepend(QVariantMap{{"name", name.trimmed()}, {"ids", tracks}});
    emit playlistsChanged();
    emit libraryEdited();
}

void MusicController::addTrack(QString title, QString artist, QString album, QUrl url, int seconds, int artwork)
{
    const QStringList covers = {"neon-horizon.png", "midnight.svg", "after-hours.svg", "sunset.svg", "coast.svg"};
    m_tracks.append(QVariantMap{
        {"id", m_tracks.size()}, {"title", title}, {"artist", artist}, {"album", album},
        {"url", url}, {"cover", "qrc:/assets/images/" + covers.at(artwork)},
        {"duration", seconds * 1000}, {"favorite", false}, {"radio", url.scheme() == "https"}
    });
}

void MusicController::start()
{
    m_error.clear();
    const QUrl url = current()["url"].toUrl();
    if (m_player.source() != url || m_player.mediaStatus() == QMediaPlayer::InvalidMedia)
        m_player.setSource(url);
    else
        m_player.setPosition(0);
    m_player.play();
    emit currentChanged();
    emit queueChanged();
}

void MusicController::toggle()
{
    if (m_player.isPlaying()) {
        if (current()["radio"].toBool())
            m_player.stop();
        else
            m_player.pause();
    } else if (!m_error.isEmpty() || m_player.mediaStatus() == QMediaPlayer::EndOfMedia) {
        start();
    } else {
        m_player.play();
    }
}

void MusicController::next()
{
    m_index = (m_index + 1) % m_order.size();
    start();
}

void MusicController::previous()
{
    m_index = m_index > 0 ? m_index - 1 : m_order.size() - 1;
    start();
}

void MusicController::choose(int id)
{
    const int index = m_order.indexOf(id);
    if (index < 0)
        return;
    m_index = index;
    start();
}

void MusicController::playList(const QList<int> &ids, int first)
{
    if (!ids.contains(first))
        return;
    for (int id : ids) {
        if (id < 0 || id >= m_tracks.size())
            return;
    }
    m_originalOrder = ids;
    m_order = ids;
    m_index = ids.indexOf(first);
    if (m_shuffle)
        setShuffle(true);
    start();
}

void MusicController::setShuffle(bool enabled)
{
    const int currentId = m_order.at(m_index);
    m_shuffle = enabled;
    m_order = m_originalOrder;
    m_index = m_order.indexOf(currentId);
    if (enabled) {
        m_order.move(m_index, 0);
        m_index = 0;
        std::shuffle(m_order.begin() + 1, m_order.end(), *QRandomGenerator::global());
    }
    emit queueChanged();
}

void MusicController::addFiles(const QList<QUrl> &urls)
{
    QList<int> selection;
    for (const auto &url : urls) {
        if (!url.isLocalFile() || !QFileInfo(url.toLocalFile()).isFile())
            continue;
        int id = 0;
        while (id < m_tracks.size() && m_tracks[id].toMap()["url"].toUrl() != url)
            ++id;
        if (id == m_tracks.size())
            addTrack(QFileInfo(url.toLocalFile()).completeBaseName(), "Local file", "", url, 0, 0);
        if (!selection.contains(id))
            selection.append(id);
    }
    if (!selection.isEmpty()) {
        emit tracksChanged();
        emit libraryEdited();
        playList(selection, selection.first());
    }
}

void MusicController::toggleFavorite(int id)
{
    if (id < 0 || id >= m_tracks.size())
        return;
    auto track = m_tracks[id].toMap();
    track["favorite"] = !track["favorite"].toBool();
    m_tracks[id] = track;
    emit tracksChanged();
    emit currentChanged();
    emit libraryEdited();
}

void MusicController::readMetadata()
{
    auto track = current();
    if (!track["url"].toUrl().isLocalFile() || m_player.source() != track["url"].toUrl())
        return;
    const auto data = m_player.metaData();
    const QString title = data.stringValue(QMediaMetaData::Title);
    QString artist = data.stringValue(QMediaMetaData::ContributingArtist);
    if (artist.isEmpty())
        artist = data.stringValue(QMediaMetaData::AlbumArtist);
    if (!title.isEmpty())
        track["title"] = title;
    if (!artist.isEmpty())
        track["artist"] = artist;
    track["album"] = data.stringValue(QMediaMetaData::AlbumTitle);
    if (m_player.duration() > 0)
        track["duration"] = m_player.duration();

    QImage cover = data.value(QMediaMetaData::CoverArtImage).value<QImage>();
    if (cover.isNull())
        cover = data.value(QMediaMetaData::ThumbnailImage).value<QImage>();
    if (!cover.isNull()) {
        QBuffer buffer;
        buffer.open(QIODevice::WriteOnly);
        if (cover.scaled(480, 480, Qt::KeepAspectRatio, Qt::SmoothTransformation).save(&buffer, "JPG"))
            track["cover"] = "data:image/jpeg;base64," + QString::fromLatin1(buffer.data().toBase64());
    }
    m_tracks[m_order[m_index]] = track;
    emit tracksChanged();
    emit currentChanged();
}

void MusicController::readLevel(const QAudioBuffer &buffer)
{
    if (!buffer.isValid() || m_timer.elapsed() < 55)
        return;
    m_timer.restart();
    const auto format = buffer.format();
    const auto *samples = buffer.constData<char>();
    float peak = 0;
    for (int i = 0; i < buffer.sampleCount(); i += 8)
        peak = std::max(peak, std::abs(format.normalizedSampleValue(samples + i * format.bytesPerSample())));
    m_level = peak;
    emit levelChanged();
}

QString MusicController::timeText(qint64 milliseconds) const
{
    const auto seconds = milliseconds / 1000;
    return QString("%1:%2").arg(seconds / 60, 2, 10, QChar('0')).arg(seconds % 60, 2, 10, QChar('0'));
}
