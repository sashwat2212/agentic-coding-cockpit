---
name: gpu-ml-perf-audit
description: Audit PyTorch, Triton (@triton.jit), vLLM, and PEFT/LoRA code for tensor shape/stride bugs, dtype/precision stability, VRAM pressure, CPU-GPU sync stalls, and benchmark reproducibility.
---

# GPU & ML Performance Audit

Systematic checklist for auditing PyTorch, Triton kernels, vLLM serving plugins, and PEFT/LoRA subspace math (such as `loraspec`).

## 1. Tensor Shapes, Strides & Triton Tile Masks
- Confirm explicit shapes and contiguity assumptions (`x.is_contiguous()`, explicit stride parameters `stride_xm`, `stride_xk`) before passing pointers to `@triton.jit` kernels.
- Verify every `tl.load` and `tl.store` guards boundary tiles with explicit masks (`(offs_m[:, None] < M) & (offs_k[None, :] < K)`) and safe `other=0.0` fills.
- Check non-power-of-two batch sizes, sequence lengths, and LoRA ranks (`r=4, 8, 12, 16, 32`) as well as empty-token / zero-adapter edge cases.

## 2. Dtype & Numerical Stability
- Accumulate Triton dot-product reductions and SVD / Grassmann / KnOTS inner products in `fp32` (`tl.float32` / `torch.float32`) before downcasting to `bf16` or `fp16`.
- Guard against rank-deficient adapters, zero-norm rows/columns, division by zero, and `NaN`/`Inf` propagation.
- Verify deterministic behavior or explicit seed handling (`torch.manual_seed`, `torch.use_deterministic_algorithms`) in benchmarks.

## 3. VRAM Pressure & CPU-GPU Sync Stalls
- Never materialize dense `[D_out, D_in]` delta matrices when factorized `(B @ A)` algebra suffices.
- Hunt for hidden GPU-to-CPU synchronization stalls inside hot loops: `.item()`, `.cpu()`, `.tolist()`, Python `if tensor:` checks, or unbuffered `print(tensor)`.
- Wrap evaluation, spectral auditing, and inference paths in `torch.inference_mode()`.

## 4. Portability & Reproducibility
- Keep Linux-only dependencies (`triton`, `vllm`, CUDA extensions) lazily imported so CPU/macOS test suites (`pytest -m "not cuda"`) stay green.
- Report benchmark timings with explicit warmup iterations, `torch.cuda.synchronize()` around timers, hardware metadata, dtype, and batch/rank configuration.
