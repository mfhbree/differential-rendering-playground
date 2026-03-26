# Differentiable Rendering Playground

This repository contains an educational notebook, `hackathon_activation_optimization.ipynb`, for experimenting with differentiable rendering using `diffvg` (`pydiffvg`) and CLIP-based objectives.

## Open in Google Colab

Run the notebook on Colab (no local setup): `https://colab.research.google.com/drive/113MqrpFdbuqwWE79iZAx-Y5eFuV9JMkH?usp=sharing`

The goal is to let people play with vector graphics optimization by changing:
- the **generator** (how images are parameterized),
- the **critic** (how images are scored),
- and optimization settings (steps, learning rates, image size, logging cadence).

## Example output

The notebook writes outputs to `results/<run_name>/` (iteration frames, `final.png`, and `out.mp4`).
This repo also includes a small `result/` folder with example frames/video for easy README embedding.

Example key frames (side-by-side): `iter_0`, `iter_100`, `iter_495`

<table>
  <tr>
    <td align="center"><code>iter_0.png</code></td>
    <td align="center"><code>iter_100.png</code></td>
    <td align="center"><code>iter_495.png</code></td>
  </tr>
  <tr>
    <td><img src="result/iter_0.png" width="240" /></td>
    <td><img src="result/iter_100.png" width="240" /></td>
    <td><img src="result/iter_495.png" width="240" /></td>
  </tr>
</table>

Video: `result/trit-logo.mp4`

<video src="result/trit-logo.mp4" controls muted loop playsinline width="720">

</video>

[Open video directly](result/trit-logo.mp4)

## What the notebook teaches

The notebook follows a simple loop:
1. A generator renders a vector image.
2. A critic scores that image.
3. Gradients are backpropagated to vector parameters.
4. Shapes update and the image improves over time.

## Generators

- **`TriangleGenerator`**: builds images from many colored triangles. Fast and expressive.
- **`CurvesGenerator`**: builds images from Bezier curves. More stylized, often slower.

Both expose trainable parameters (positions, colors, control points), so users can learn how vector primitives optimize differently.

## Critics

- **`ClipCritic`**: text-guided optimization with OpenCLIP prompts (semantic objective).
- **`ImageCritic`**: reference-image matching objective (reconstruction objective).

This makes it easy to switch between "draw what this text describes" and "recreate this image."

## Runtime targets

The notebook is **built for Google Colaboratory first**, and also supports local runs.

- **Google Colab**: setup cells install/build dependencies and guide image upload for `ImageCritic`.
- **Local**: fully supported; a **GPU is recommended** for faster CLIP/model computation.
  - On Apple Silicon, diffvg itself is typically CPU-bound (no CUDA backend), but the notebook still runs.

## Local setup (uv)

### 1) Install uv

Install from the official docs: [https://docs.astral.sh/uv/](https://docs.astral.sh/uv/)

### 2) Install Python dependencies

```bash
uv sync
```

### 3) Build/install diffvg (`pydiffvg`)

```bash
mkdir -p modules
git clone --recursive https://github.com/BachiLi/diffvg.git modules/diffvg
./scripts/install_diffvg.sh
```

Notes:
- You may need Xcode Command Line Tools on macOS: `xcode-select --install`
- You may also need `cmake` and a working C++ toolchain.
- On very recent macOS/Xcode toolchains, diffvg C++ deps can be brittle. If needed, use Colab or a Linux environment.

### 4) Start Jupyter

```bash
uv run jupyter lab
```

Then open `hackathon_activation_optimization.ipynb`.

## Suggested first experiments

- Change CLIP prompts to see semantic drift.
- Switch to `ImageCritic` and upload/select a custom target image.
- Reduce `canvas_size` and shape count for speed; increase them for fidelity.
- Compare triangle vs curve generators with the same critic.

