#import "/lib/adapters/craken.typ": *

// ── The cover ───────────────────────────────────────────────────────────────
// Every field is optional: leave one out and its line disappears.
#show: report.with(
  course: "NVIDIA OpenHackathon @ CINECA",
  lab: "Report",
  title: [torteLLMini],
  subtitle: [A family of handmade Italian LLMs],
  authors: (
    (name: "Leonardo Bertolani", email: "leonardobertolani10@gmail.com"),
    (name: "Pietro Carrucciu", email: "pietro@carrucciu.com"),
    (name: "Samuele Tondelli", email: "><>"),
  ),

  fields: (("Mentors", [Marina Iuliana Aur (Post-training @ Minerva), Marco Morini (PhD @ AImageLab), Andrea Pilzer (Solution Architect @ NVIDIA)]),),        // more lines on the cover
  date: datetime(year: 2026, month: 10, day: 29), // auto: today
  // logo: read("figures/logo.png", encoding: none),
  contents: true,
  // heading-numbering: "a)",   // one section per question: a), b), c)
)

#lede[
  #title()[Introduction]
  The TorteLLMini project was born as a simple small-language-model experiment, but quickly grew in scope. We learned the extreme importance of pre-train data quality and diversity, optimizer dynamics, mid- and post-training evaluation, and multi-GPU training empirics. 
  #linebreak()#linebreak()
  Luckily, we were accepted for NVIDIA's OpenACC hackathon hosted by CINECA HPC infrastructure, giving us access to their A100 nodes and a dedicated DGX-SM6 B300 cluster. Special thanks to Costanza Mazza and Tosin Adesuyi (NVIDIA) for event planning and support, and our mentors Marina, Andrea and Marco for mentorship while scaling our experiments.
  #linebreak()#linebreak()
  Data and source-code can be found in the related repositories:
  - Language Model: https://github.com/SamueleTondelli/pavullmo
  - Data-pipeline: https://github.com/SamueleTondelli/dataset 
  - Dataset: https://huggingface.co/datasets/TorteLLM/fw2-hq-filtered
  #linebreak()#linebreak()
  TorteLLMini will return for NVengers OOMsday...
]
#pagebreak()

= Data  <sec:data>

After auditing multiple italian-language sources, we realized that a high-quality pretrain required additional cleaning and preprocessing. For this reason, pre-training, mid-training, and supervised fine-tuning (SFT) contain only Italian text processed through a deterministic filtering pipeline and sharding. To isolate data quality from modeling, we also evaluate unfiltered pretraining control and compare across downstream evaluations.

We acknowledge that, even after extensive filtering, foreign language sentences may still appear inside predominantly Italian pages.

== Pre-training: Filtered Italian FineWeb2-HQ <sec:data-fw2>

We start from the `ita_Latn` split of `epfml/FineWeb2-HQ`. These constitute the top 10% high-quality web documents selected by EPFL after text extraction (`Trafilatura`), language identification (`GlotLID`), deduplication, and PII anonymization. We designed a cleaning pipeline to further refine the selection:


1. *Basic Filters:* Keep only documents with `language_score >= 0.98`, character length `500 <= chars <= 50,000`, percentage of non alphanumeric characters `<= 0.30`. We further exclude `13273` low quality domains we previously identified by clustering on raw `FineWeb2`.

2. *XLM-RoBERTa 3-way classifier:* We employ FacebookAI's `xlm-roberta-base` and only retain documents the FFN head predicts as `good_text`, while rejecting `word_salad` and `legible_bad`. 

3. *Perplexity difference:* given two LMs, one trained on clean text and one on "word salads", we only retain documents satisfying $H_"good" - H_"wordsalad" <= -0.06563$.

Starting from 262 shards, the cleaning pipeline retains  13.73M documents for a total of 43.79B characters (67.95% of original docs, 68.80% of original characters) compressed into a 20GB Parquet (@fig:data-funnel/*, @tab:fw2-funnel*/). The final dataset is then tokenized to 10.37B tokens with our Tokenizer v1 (@sec:tok-v1) and 10.21B tokens with Tokenizer v2 (@sec:tok-v2). We also establish a fixed 20.00M token validation split. 

#figure(
  image("figures/data-funnel.png", width: 42em),
  caption: [Pre-training filtering funnel (left) and rejection-reason breakdown (right) for `fw2-hq-filtered`.],
) <fig:data-funnel>

/*
#figure(
  table(
    columns: 3,
    table.header(
      [Pipeline Stage],
      [Documents & Characters],
      [Rejections],
    ),
    [`FineWeb2-HQ ita_Latn`], [20.20M, 63.64B chars], [--],
    [Basic Filters], [14.91M], [`too_short` 15.3% #linebreak() `bad_domain` 5.2% #linebreak() `lang` 5.2% #linebreak()  `too_long` 0.5%],
    [XLM-R 3-way classifier], [14.55M], [`word_salad` 1.55% #linebreak() `legible_bad` 0.23%],
    [Perplexity difference filter], [13.73M],   [`gpt_score` 4.09%],
    [*Total:*`TorteLLM/fw2-hq-filtered`], [*13,726,670 docs*, *43.79B chars *], [*31.20%*],
  ),
  caption: [Document filtering funnel for `TorteLLM/fw2-hq-filtered` across all 262 processed shards.],
) <tab:fw2-funnel>
*/



== Mid-training Dataset <sec:midtrain-data>

The main purpose of midtraining is to extend context from 1024 to 4096 tokens with YaRN. We apply learning rate annealing (increases followed by cooldowns) on longform Italian prose from a 2.01B token mixture (`midtrain_4k_tokv2`) from complementary document sources (@fig:midtrain-mix). Additionally: 
- for long web slices, we apply additional midtraining hygiene (`mt_hygiene`) to drop machine translation farms, spam TLDs, ToS/privacy pages, aggregators, DocPlayer, and Wikipedia duplicates
- Wikipedia pages are stripped  navigation tails (`1.75M` tails removed) and disambiguation pages
- `FinePDFs-edu` restricts to `docling` originated, non-truncated, unique educational PDFs with `edu_score >= 1.5` and `full_lid >= 0.95`.

Documents are then packed into 4096 token sequences using best-fit decreasing (`min_remainder=256`, trailing sentinel pad), achieving a 99.65% packing efficiency. This results into a 2.01 B real tokens dataset (7.10M pad tokens across 492K blocks anf 1.077M EOS tokens) a 21.68M token validation split.

#figure(
  image("figures/midtrain-mix.png", width: 42em),
  caption: [Mid-training source shares, upstream retention rates, and long-document (`>=1k / >=2k / >=4k`) token coverage.],
) <fig:midtrain-mix>

== SFT Dataset <sec:sft-data>

The supervised finetuning data mixture (`sft_mix_4096_tokv2`) combines three Italian instruction & chat sources, with context length capped to 4096 tokens. We also add `<system>`, `<user>`, and `<assistant>` role tokens (masked from the loss).

- `DeepMount0/due-chiacchiere`: Italian only SFT dataset for general purpose conversations. We only drop sequences exceeding 4096 tokens.
- `sapienzanlp/dromedario-3`: Italian IT-SFT corpus derived from `Tülu 3`. We retain native Italian and selected `TranslateGemma-27B` translations that match our qualitu filters. We excluded math and code subsets.
- `nvidia/Nemotron-Post-Training-Dataset-v2` (Italian split translated by Qwen): reasoning traces stripped to keep only final answers. We remove excessively specific technical prompts.

Tokenized with Tokenizer v2 (@sec:tok-v2), one full SFT epoch consists of 2024 steps at global batch size 256, 645.8M tokens across ~518k sequencesm for a grand total of  \~0.65B tokens.

/*TODO: verify exact train/val/test conversation and assistant-token counts from Curiosity `sft_mix_4096_tokv2` metadata_). _(The SFT hyperparameter sweeps are detailed in the Post-training section.*/

The SFT dataset is built on a mixture of three SFT italian datasets: due-chiacchiere (https://huggingface.co/datasets/DeepMount00/due-chiacchiere), dromedario 3 (https://huggingface.co/datasets/sapienzanlp/dromedario-3-sft-dataset) and NVIDIA Nemotron (https://huggingface.co/datasets/nvidia/Nemotron-Post-Training-Dataset-v2)

These is the first sweep for hyperparameter tuning:
#table(
  columns: 9,
  table.header(
    [Index],
    [Label],
    [Optimizer],
    [Peak LR],
    [Min LR],
    [Global BS (`bs × 8 × ga`)],
    [WD],
    [Dropout],
    [Schedule],
  ),
  [`0`], [`adamw_lr3e5_bs64`], [`adamw`], [`3e-5`], [`3e-6`], [`64` (`8×8×1`)], [`0.01`], [`0.0`], [`cosine`],
  [`1`], [`adamw_lr6e5_bs64`], [`adamw`], [`6e-5`], [`6e-6`], [`64` (`8×8×1`)], [`0.01`], [`0.0`], [`cosine`],
  [`2`], [`adamw_lr1e4_bs64`], [`adamw`], [`1e-4`], [`1e-5`], [`64` (`8×8×1`)], [`0.01`], [`0.0`], [`cosine`],
  [`3`], [`adamw_lr2e4_bs64`], [`adamw`], [`2e-4`], [`2e-5`], [`64` (`8×8×1`)], [`0.01`], [`0.0`], [`cosine`],
  [`4`], [`adamw_lr1e4_bs128`], [`adamw`], [`1e-4`], [`1e-5`], [`128` (`8×8×2`)], [`0.01`], [`0.0`], [`cosine`],
  [`5`], [`adamw_lr1e4_wd05_do05`], [`adamw`], [`1e-4`], [`1e-5`], [`64` (`8×8×1`)], [`0.05`], [`0.05`], [`cosine`],
  [`6`], [`muon_lr8e5_bs64`], [`muon_adamw`], [`8e-5`], [`8e-6`], [`64` (`8×8×1`)], [`0.01`], [`0.0`], [`cosine`],
  [`7`], [`muon_lr2e4_bs64`], [`muon_adamw`], [`2e-4`], [`2e-5`], [`64` (`8×8×1`)], [`0.01`], [`0.0`], [`cosine`],
)



#pagebreak()
= Tokenizer <sec:tok>

We train an Italian BPE tokenizer with byte fallback and seven reserved control tokens (`UNK=0`, `BOS=1`, `EOS=2`, `PAD=3`, `<system>=4`, `<user>=5`, `<assistant>=6`) for a total vocabulary size of 16384. Documents are encoded as `[BOS, content..., EOS]` into flat, little endian `uint16` shards.

== Vocabulary Size <sec:tok-size>

Before scaling, we selected 16384 as vocabulary size with a BPE ablation over 4k to 32k vocabulary sizes on an italian mixture of FineWeb2, FineEdu-PDFs and FineWiki. By training the same 30M-parameter model on a fixed set of 300M tokens, we compared different tokenizer sizes on UTF-8 byte exposure (coverage) and tokenizer validation BPB.

#figure(
  table(
    columns: 7,
    table.header(
      [Vocab],
      [Bytes/tok],
      [Fertility],
      [Bytes/GFLOP],
      [KB/s],
      [Emb. Share],
      [Val BPB (`lr=6e-4` / `1.2e-3`)],
    ),
    [4096], [2.850], [2.281], [8.55], [138.5], [4.8%], [1.277 / --],
    [8192], [3.756], [1.731], [10.86], [172.6], [9.1%], [1.281 / --],
    [12288], [4.127], [1.575], [11.52], [179.6], [13.0%], [1.277 / --],
    ..highlight-row([16384], [4.349], [1.495], [11.73], [180.6], [16.7%], [1.261 / 1.227]),
    [20480], [4.503], [1.444], [11.76], [180.0], [20.0%], [1.271 / 1.223],
    [24576], [4.618], [1.408], [11.68], [175.5], [23.1%], [1.264 / 1.219],
    [32768], [4.788], [1.358], [11.40], [166.8], [28.6%], [1.256 / --],
  ),
  caption: [Earlier `4k`--`32k` vocabulary screening (`437.5 MB` raw Italian text, seed 42, `d=512` backbone). `m32k` was excluded after screening due to embedding overhead and slower throughput.],
) <tab:tok-size>

#figure(
  image("figures/tok-vocab-size-ablation.png", width: 42em),
  caption: [Earlier `4k`--`32k` vocabulary-size ablation: (a) steady raw-text throughput and compute efficiency plateau at `16k`--`20k`; (b) validation BPB across screening (`437 MB`) and 2-seed main confirmation (`2.32 GB`).],
) <fig:tok-size>

Compression and language-model BPB improve smoothly with vocabulary size, but with diminishing returns past `16k`: at `437 MB` (`lr=1.2e-3`), `16k` sits at the throughput peak (*180.6 KB/s*) and compute-efficiency knee (*11.73 B/GFLOP*), whereas `32k` inflates tied embeddings to *28.6%* of the `d=512` backbone and slows throughput by *7.6%*. In the 2-seed `2.32 GB` confirmation, `24k` leads `16k` by `0.0144` BPB (`1.0518` vs. `1.0662`) with `+4.1M` extra embedding parameters. Complementary exposure diagnostics from an earlier `4K`--`32K` sweep (`tokenizer-selection`) further showed rare/under-trained pieces (`<100` training occurrences) exploding from `2,160` at `20K` to `6,045` at `24K` and `15,202` at `32K`. Rounding to `16,384` keeps embedding capacity compact (`4.2%` at our final 300M `d=768` scale), maximizes raw-text throughput, and aligns cleanly to GPU tensor dimensions.

== Tokenizer v1 <sec:tok-v1> 

Our initial tokenizer (`fw2hq_16k_pavullmo`) has been  trained on a 1 GB byte budget (`342,915` Chunk-2 documents, `7,008` val holdout skipped) with default SentencePiece settings (`character_coverage=1.0`, whitespace normalization enabled, unsplit digits), revealed two severe pathologies once we began 10B pre-training and prepared for mid-training/SFT:

1. *32% vocabulary waste:* Setting `character_coverage=1.0` forced SentencePiece to allocate *5,237 single-character pieces*—including *4,823 non-Latin symbols* (CJK, Cyrillic, Arabic, rare Unicode)—leaving only *10,871* multi-character Latin/Italian subwords out of 16,384.
2. *Destructive whitespace normalization & inconsistent numbers:* Default whitespace collapsing erased `\n`, `\n\n`, and indentation (`0` newline/whitespace tokens; *0–10%* exact round-trip fidelity across Web, Wikipedia, and PDFs), while `184` arbitrary multi-digit chunks fragmented numerical consistency.

== Tokenizer v2 <sec:tok-v2>

We therefore trained Tokenizer v2 (`fw2hq_16k_v2`) on 1 GB of the full `fw2-hq-filtered` corpus (`310,301` train docs, `6,184` val skipped) with `character_coverage=0.9995`, `preserve_whitespace=true`, and `split_digits=true` (@tab:tok-v1-v2).

#figure(
  table(
    columns: 4,
    table.header(
      [Metric],
      [Tokenizer v1 (`fw2hq_16k_pavullmo`)],
      [Tokenizer v2 (`fw2hq_16k_v2`)],
      [Change (v1 $arrow.r$ v2)],
    ),
    [Settings], [`cov=1.0`, default ws, unsplit digits], [`cov=0.9995`, `preserve_ws`, `split_digits`], [Lossless + digit-clean],
    [Single-char / Non-Latin pieces], [5,237 / 4,823], [*174 / 44*], [*-96.7% / -99.1%*],
    ..highlight-row([Multi-char Latin subwords (`>=2` chars)], [10,871 (66.4%)], [15,914 (97.1%)], [+5,043 (+46.4%)]),
    [Whitespace / newline pieces], [0], [*77*], [Newlines & indent preserved],
    [Multi-digit pieces], [184], [*0*], [Uniform 1-digit encoding],
    [Exact round-trip (Web / Wiki / PDF)], [10% / 0% / 0%], [*100% / 100% / 100%*], [*Lossless*],
    [Full `fw2hq` train tokens (43.44 GB)], [10.373B (4.187 B/tok)], [*10.210B (4.254 B/tok)*], [*-1.57% tokens (+1.60% B/tok)*],
    [10B Pretrain val CE / BPB (`lr=4e-3`)], [2.5221 nats / 0.8727 bpb], [2.5754 nats / 0.8742 bpb], [+0.0015 bpb _(incl. newlines)_],
  ),
  caption: [Tokenizer v1 vs. v2 vocabulary composition, round-trip fidelity, corpus compression, and matched 10B pre-training bits-per-byte (BPB).],
) <tab:tok-v1-v2>

#figure(
  image("figures/tok-v1-vs-v2-vocab.png", width: 42em),
  caption: [Reallocation of the 16,384 vocabulary slots from rare single-character/non-Latin symbols in v1 to Italian subwords and whitespace tokens in v2.],
) <fig:tok-vocab>

Reclaiming 5,043 subword slots more than compensated for the extra tokens needed to encode newlines and single digits: full-corpus compression improved by *+1.60%* (`4.187` $arrow.r$ `4.254` bytes/token, saving 163M tokens per epoch), while matched 10B pre-training bits-per-byte remained virtually unchanged (`0.8727` vs. `0.8742` bpb) despite v2 now modeling full paragraph structure and formatting.

== Italian Fertility & Compression vs. External Baselines <sec:tok-fertility>

We benchmarked our 16k tokenizers against the three external baselines used in our evaluation suite—*Minerva-350M* (32k Italian-English), *SmolLM2-360M* (49k English-centric), and *Qwen2.5-0.5B* (152k multilingual)—across 500 documents per domain on Italian Web (`fw2hq`), Wikipedia (`wiki_it`), and Educational PDFs (`finepdfs_it`; @tab:tok-fertility).

#figure(
  table(
    columns: 6,
    table.header(
      [Tokenizer],
      [Vocab],
      [Emb. Share],
      [Web (tok/w | B/tok)],
      [Wiki IT (tok/w | B/tok)],
      [FinePDFs IT (tok/w | B/tok)],
    ),
    [torteLLMini v1 (ours)], [16,384], [4.2%], [1.578 | 4.107], [*1.667* | *4.009*], [1.585 | 4.153],
    ..highlight-row([torteLLMini v2 (ours)], [16,384], [4.2%], [1.551 | 4.177], [1.690 | 3.956], [1.584 | 4.157]),
    [Minerva-350M], [32,768], [~10%], [1.555 | 4.166], [1.686 | 3.965], [1.588 | 4.146],
    [Qwen2.5-0.5B], [151,665], [27.5%], [1.891 | 3.427], [1.992 | 3.357], [1.936 | 3.400],
    [SmolLM2-360M], [49,152], [13.0%], [2.271 | 2.853], [2.376 | 2.813], [2.351 | 2.800],
  ),
  caption: [Italian fertility (tokens/word, lower is better) and compression (UTF-8 bytes/token, higher is better) across three domains (500 docs/domain). Embedding share denotes tied embedding fraction of total model parameters.],
) <tab:tok-fertility>

#figure(
  image("figures/tok-fertility-comparison.png", width: 42em),
  caption: [Cross-model Italian tokenizer fertility by domain (left) and compression vs. vocabulary-size Pareto frontier (right).],
) <fig:tok-fertility>

Despite using half the vocabulary of Minerva-350M, one-third that of SmolLM2, and one-ninth that of Qwen2.5, *torteLLMini v2* achieves the *lowest Italian fertility on Web (`1.551` tok/word) and FinePDFs (`1.584` tok/word)*—matching Minerva's 32k bilingual tokenizer while requiring *15--18% fewer tokens than Qwen2.5* and *29--33% fewer tokens than SmolLM2*. At 300M scale (`d=768`), keeping `V=16,384` caps tied embeddings at *12.58M parameters (4.2%)*—preserving *95.8%* of model capacity for transformer blocks (compared to 72.5% in Qwen2.5-0.5B) and accelerating both softmax compute and effective context span per token.

#pagebreak()
= Model <sec:model>

The baseline architecture is a dense, PreNorm decoder-only transformer, with `GroupedQueryAttention` and residual connections.

All models are configured with `qk_norm = true`, `split_qkv_projections = true` and `canon_layers = false`. 

#table(
  columns: (auto, 1fr),
  align: (start, start),
  table.header(
    [Property], [Value],
  ),
  [Parameters], [299,505,408 trainable],
  [Transformer blocks], [18],
  [Hidden dimension], [768],
  [Attention], [Causal GQA with 6 Q heads, 3 K/V],
  [Head dimension], [128],
  [Feed-forward network], [SwiGLU, `ffn_dim=6144`],
  [Normalization], [RMSNorm (PreNorm, and on projections before RoPE)],
  [Position encoding], [RoPE(`10000`)],
  [Context], [1024 tokens (pretraining)],
  [Vocabulary], [16,384 tokens],
  [Output head], [Tied to input token embeddings],
  [Q/K/V parameters], [Separate projections, concatenated for the forward projection],
  [Attention projection bias], [Disabled],
  [FFN linear biases], [Enabled],
  [Dropout], [0.0],
  [Canon convolution layers], [Disabled],
  [Initialization], [`gpt_scaled`, standard deviation 0.02; residual output projections scaled by `1/sqrt(2 × 18)`],
)

== torteLLMino (300M) <sec:model-300>



#pagebreak()
= Optimizer <sec:opt>

#pagebreak()
= Experiments <sec:exp>

== Curiosity-v2 Training Throughput tests

We started with a batch size sweep across all 8xB300s with the @sec:model-300 model. Per-GPU metrics are highlighted with `1GPU`:

#figure(
  table(
  columns: 8,
  table.header(
    [`1GPU` BS],
    [toks/step],
    [median tok/s],
    [max tok/s],
    [`1GPU` tok/s],
    [ms/step],
    [Peak VRAM],
    [speedup/16]
  ),
  [16],	[131,072],	[1,089,286.9],	[1,093,004.6], [136,160.9], [120.33],	[21.87],	[-],
  [32],	[262,144],	[1,708,842.9],	[1,710,010.9],	[213,605.4],	[153.40],	[39.72],	[1.57×],
  [64],	[524,288], [2,194,956.9],	[2,198,002.8],	[274,369.6],	[238.86],	[75.43],	[2.02×],
  [128],	[1,048,576], [2,542,782.4], [2,546,131.5], [317,847.8],	[412.37],	[146.86], [2.33×],
 ),
 caption:[Pre-speedup training throughput.],
)<tab:>

The compute overhead is \~65.3ms of fixed per-step cost. With `nsys`, we identified some of the bottlenecks.
#linebreak()\
=== Muon bottleneck

Muon runs NS(5) in `eager` mode for all 126 attention matrices, accounting for \~37ms of overhead alone, or 4284 GPU ops/step (ten times a single forward pass). Additional latency is caused by the TP mismatch between the GPU's kernel execution speed and the CPU kernel launch speed. 

To fix this, we can collapse the 126 matrices in one of four shape buckets with matching kernels, which could drop the CPU launch overhead to less than 0.5-1ms.

ZeRO-1 sharding of NS(5) execution, splitting the 126 matrices across 8 GPUs, can also save us around \~30ms. Right now this computation is replicated (redundant) individually across all B300s.
#linebreak()

=== Synchronous `.item()` stalls

The Device-to-Host copy loses GPU time at pipeline boundaries, caused by the 4$times$ `.item()` calls present in `compute_loss()` right before `loss.backward()`. The CPU takes \~43.8ms to compute `nll_loss_forward_reduce`, which accumulates at every step of gradient accumulation.

The second source of `.item()` calls is in the gradient clipping function (`clip_grads_with_norm_`), before `optimizer_step`. The `isNaN/isInf` check requires the CPU (blocking) to obtain the total norm; then, there's a second sync after scaling the gradient.
#linebreak()

=== `parameter.grad.clone()`

Porting the code from a single GPU setting inherited the gradient accumulation logic, which allocated the older microbatches in normal allocator memory pre-emptively. Adding a `grad_accum_steps > 1` guard saved us $18 times (7_"linear weights" + 3_"FFN bias" + 4_"RMSNorm Weights")=254$ unnecessary `cudaMemcpyAsync`. Over 5 steps, these amounted to 1270 GPU ops and \~1.20GB of FP32 gradients, wasting bandwidth and VRAM.
#linebreak()

=== Fix

Our fixes (distributed Newton-Schulz(5), single gradient update `.item()` call, gradient accumulation guard) halved the overhead latency and led to a +11% speedup in the `BS=128` case.

#figure(
  table(
  columns: 8,
  table.header(
    [`1GPU` BS],
    [toks/step],
    [med tok/s],
    [max tok/s],
    [`1GPU` tok/s],
    [ms/step],
    [VRAM],
    [speedup/16]
  ),
  [16], [131,072], [#comment(position: bottom, target: [1,878,634.9])[+72.5%]], [1,904,502.2], [234,829.4], [#comment(position: bottom, target: [69.77])[-50.56 ms]], [21.87], [-],
  
  [32], [262,144],
  [#comment(position: bottom, target: [2,384,015.1])[+39.5%]],
  [2,394,651.8], [298,001.9],
  [#comment(position: bottom, target: [109.96])[-43.44 ms]],
  [39.72], [1.27×],
  
  [64], [524,288],
  [#comment(position: bottom, target: [2,693,152.5])[+22.7%]],
  [2,695,043.2], [336,644.1],
  [#comment(position: bottom, target: [194.67])[-44.19 ms]],
  [75.43], [1.43×],
  
  [128], [1,048,576],
  [#comment(position: bottom, target: [2,826,580.1])[+11.2%]],
  [2,830,817.0], [353,322.5],
  [#comment(position: bottom, target: [370.97])[-41.40 ms]],
  [146.86], [1.50×],
  ),
  caption:[Improvements are ],
) <tab:bs-speedup>


For a 8xB300, batch size `128` training run, the extrapolation predicts:
- \~35 minutes for a 6B token workload
- \~2 hours for a 20B token one
We suspect additional train-time memory optimization may allow us to scale to `bs=256`, which could drive an additional 8% speedup.

#figure(
  image("figures/bs-scaling.png", width: 40em),  
  caption: [Scaling curve extrapolation of median tok/s wrt batch-size.],
) <fig:bs-scaling>



// 1. Muon scale invariance; 2. NS to momentum (Jordan et a. 2024) --> higher learning rate expand hidden norms but gradients are reduced proportionally; 3. weight decay decouples from GD and impacts equilibrium and effective angular (collapsed on norm) step size.
// 4. lr=0.004, mwd =0.05 after first sweep with loss 2.67383 on first dataset
// 5. EOS: how muon and adamw couple. three options: raise muon alone (keep mu x lambda constant), increase wd, or scaling both muon and adamw. Across 17 1.6Btok runs we found that: (a) decoupled scaling fails; (b) scaling both together reached 2.77 on main dataset, jlr = 0.012 ~ 0.016; (c) attention_value carried most gradient norm and sharpness; qk-norm stabilized
// 6. RMSNorm had high sharpness at high LRs. We tried to reduce norm lr multiplier but that failed (Cohen 2022): Adam self stabilizes (lambda_max prop to 1/lr EOS), and lowering nlm increases curvature (lambda_max). Hence, we scale down mwd alone, keeping jlr = 3.2e-2, mwd = 0.015. With it, even 4.8e-2 converged. Confirming muon relaxation law (||W||(T) propto 1\lambda (1-e^(-T mu lambda))), jlr = 0.048 had invariant end_pnorm and angular.
// 7. We select the best jlr basin between 0.012 and 0.016. Now we polish mlr/mwd/nlm and analyse gradients across modules. Plus, we tried muon_hyperball. (a) flat optimum (2.7753) confirmed at jlr = 0.012, nlm=1, mwd = 0.035; (b) standard adamw alone underperforms adamw+muon. match_rms_adamw outperformed orig, spectral_mup, hyperball; (c) vmap search on width. activation scale was mostly O(1) for muon and spectralmup, while O(^2) for match_rms_adamw and adamw. Tradeoff: match_rms_adamw wins at full scale, hyperball/mup have width invariant stable dynamics
//8. Residuals

//#show: appendix

//= Example