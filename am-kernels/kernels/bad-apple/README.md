# bad-apple

`resources.S` 通过 `.incbin` 引用 `build/video.frame` 和 `build/audio.pcm`，
由同目录 `jntm.mp4` 生成（ffmpeg）：

```bash
mkdir -p build
ffmpeg -y -i jntm.mp4 -f image2pipe -s 80x25 -vcodec rawvideo -pix_fmt monow build/video.frame
ffmpeg -y -i jntm.mp4 -vn -acodec pcm_s16le -f s16le -ac 1 -ar 44100 build/audio.pcm
```

运行：`make vsa32-kernel NAME=bad-apple MAXCYCLES=3000000`。
