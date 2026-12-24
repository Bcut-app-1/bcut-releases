# Models BCUT fetches when they are wanted

`edgetam/` — [EdgeTAM](https://github.com/facebookresearch/EdgeTAM) (Meta: C. Zhou and others, CVPR 2025), under the
Apache License 2.0, which lies beside it. The ONNX files are unchanged from
[huggingface.co/clickup/edgetam-video-onnx](https://huggingface.co/clickup/edgetam-video-onnx).

BCUT fetches them once, when somebody first cuts out a thing they clicked on.

`dpdfnet/` — [DPDFNet](https://github.com/ceva-ip/DPDFNet) (Ceva), `dpdfnet2_48khz_hr`, under the Apache License 2.0,
which lies beside it; unchanged, as [sherpa-onnx](https://github.com/k2-fsa/sherpa-onnx) exports it to ONNX. BCUT fetches
it once, when somebody first makes a voice clear.

The models that write down what is said are fetched from [huggingface.co](https://huggingface.co), where their makers keep
them. Every file is checked before it is used, and everything is worked out on the person's own computer.
