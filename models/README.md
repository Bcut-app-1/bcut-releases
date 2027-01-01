# Models Kontracut fetches when they are wanted

`edgetam/` — [EdgeTAM](https://github.com/facebookresearch/EdgeTAM) (Meta: C. Zhou and others, CVPR 2025), under the
Apache License 2.0, which lies beside it. The ONNX files are unchanged from
[huggingface.co/clickup/edgetam-video-onnx](https://huggingface.co/clickup/edgetam-video-onnx).

Kontracut fetches them once, when somebody first cuts out a thing they clicked on.

`dpdfnet/` — [DPDFNet](https://github.com/ceva-ip/DPDFNet) (Ceva), `dpdfnet2_48khz_hr`, under the Apache License 2.0,
which lies beside it; unchanged, as [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) exports it to ONNX. Kontracut fetches
it once, when somebody first makes a voice clear.

`between/` — the net that sees how everything moves from one picture to the next, for real slow motion:
[RIFE 4.25 lite](https://github.com/hzwer/Practical-RIFE) (hzwer; first by Megvii), under the MIT licences that lie
beside it. `ORIGIN.txt` there says where it comes from and what was changed. It is fetched once, when somebody first asks
for real slow motion.

`deep/` — the net that sees how near everything in a photograph is, for depth:
[Depth Anything V2](https://github.com/DepthAnything/Depth-Anything-V2), the Small one (L. Yang and others, NeurIPS 2024),
under the Apache License 2.0, which lies beside it; unchanged, in 16 bits. `ORIGIN.txt` there says where it comes from. It is
fetched once (47 MB), when somebody first gives a picture depth.

The models that write down what is said are fetched from [huggingface.co](https://huggingface.co), where their makers keep
them. Every file is checked before it is used, and everything is worked out on the person's own computer.
