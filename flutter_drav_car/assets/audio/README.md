# 声音来源

所有WAV文件均由 tools/generate_audio.py 用数学波形合成，未复制第三方录音或人声。

- twinkle.wav：传统旋律 Ah vous dirai-je maman，即小星星旋律；本项目自行编排的音乐盒器乐版。
- frere.wav：传统旋律 Frère Jacques，即两只老虎旋律；本项目自行编排的音乐盒器乐版。
- music.wav：本项目原创背景旋律。
- 其余WAV：原创金币、拾取、开启道具、喇叭、变身、碎裂、开始、完成音效。

旋律参考：
- https://www.mutopiaproject.org/cgibin/piece-info.cgi?id=2236
- https://education.nsw.gov.au/content/dam/main-education/teaching-and-learning/curriculum/key-learning-areas/creative-arts/media/documents/creative-arts-s4-music-kasca-sequences-music-handouts-piece-9-frere-jacques.pdf

未使用中文儿歌歌词或商业演唱版本。

1.2新增engine前缀的五种行驶循环声、ambient前缀的三种环境声，以及连吃、接近避让、恢复、变身结束提醒和卡通角色短音。均为本项目数学合成音色，角色短音不使用原作配音。音效开关同时控制行驶声与环境声，音乐可独立关闭。

1.3 增加 rolling.wav 作为路面与气流底声。更新车、飞机、坦克引擎，草地、海边环境声，以及倒计时、擦身、喇叭、碰撞与碎裂短音。全部在 tools/generate_audio.py 中用固定种子、周期滤波噪声与合成波形生成。执行 python3 tools/generate_audio.py 可离线重建。

1.4 重新合成恐龙和原创小猪车手的脚步声。两种循环均为 1.1 秒、4 步。常速每步 0.275 秒，原生播放器跟随游戏速度调整播放速率。沿用原有资源文件名以兼容两端的音频通道。
