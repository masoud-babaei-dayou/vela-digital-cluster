#pragma once

#include <QAudioBufferOutput>
#include <QAudioOutput>
#include <QElapsedTimer>
#include <QMediaPlayer>
#include <QVariantMap>

class MusicController : public QObject
{
    Q_OBJECT
    Q_PROPERTY(QMediaPlayer* player READ player CONSTANT)
    Q_PROPERTY(QAudioOutput* audio READ audio CONSTANT)
    Q_PROPERTY(QVariantList tracks READ tracks NOTIFY tracksChanged)
    Q_PROPERTY(QVariantMap current READ current NOTIFY currentChanged)
    Q_PROPERTY(QList<int> upcoming READ upcoming NOTIFY queueChanged)
    Q_PROPERTY(bool shuffle READ shuffle WRITE setShuffle NOTIFY queueChanged)
    Q_PROPERTY(bool repeat MEMBER m_repeat NOTIFY repeatChanged)
    Q_PROPERTY(QVariantList playlists READ playlists NOTIFY playlistsChanged)
    Q_PROPERTY(float level READ level NOTIFY levelChanged)
    Q_PROPERTY(QString error READ error NOTIFY currentChanged)

public:
    explicit MusicController(QObject *parent = nullptr);

    QMediaPlayer *player() { return &m_player; }
    QAudioOutput *audio() { return &m_audio; }
    QVariantList tracks() const { return m_tracks; }
    QVariantList playlists() const { return m_playlists; }
    void restoreLibrary();
    QVariantMap current() const { return m_tracks.at(m_order.at(m_index)).toMap(); }
    QList<int> upcoming() const { return m_order.mid(m_index + 1); }
    bool shuffle() const { return m_shuffle; }
    float level() const { return m_level; }
    QString error() const { return m_error; }
    void setShuffle(bool enabled);

    Q_INVOKABLE void toggle();
    Q_INVOKABLE void next();
    Q_INVOKABLE void previous();
    Q_INVOKABLE void choose(int id);
    Q_INVOKABLE void playList(const QList<int> &ids, int first);
    Q_INVOKABLE void addFiles(const QList<QUrl> &urls);
    Q_INVOKABLE void toggleFavorite(int id);
    Q_INVOKABLE void createPlaylist(const QString &name, const QList<int> &ids);
    Q_INVOKABLE QString timeText(qint64 milliseconds) const;

signals:
    void tracksChanged();
    void currentChanged();
    void queueChanged();
    void repeatChanged();
    void playlistsChanged();
    void libraryEdited();
    void levelChanged();

private:
    void addTrack(QString title, QString artist, QString album, QUrl url, int seconds, int artwork);
    void start();
    void readMetadata();
    void saveLibrary();
    void readLevel(const QAudioBuffer &buffer);

    QAudioOutput m_audio;
    QAudioBufferOutput m_meter;
    QMediaPlayer m_player;
    QElapsedTimer m_timer;
    QVariantList m_tracks;
    QVariantList m_playlists;
    QList<int> m_order;
    QList<int> m_originalOrder;
    int m_index = 0;
    bool m_shuffle = false;
    bool m_repeat = false;
    float m_level = 0;
    QString m_error;
};
