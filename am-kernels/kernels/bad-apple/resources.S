.section .data
.global video_payload, video_payload_end
.p2align 3
video_payload:
.incbin "/home/sdark/vsa32/am-kernels/kernels/bad-apple/build/video.frame"
video_payload_end:

.global audio_payload, audio_payload_end
.p2align 3
audio_payload:
.incbin "/home/sdark/vsa32/am-kernels/kernels/bad-apple/build/audio.pcm"
audio_payload_end:
