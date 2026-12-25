#let meta = (
  slug: "tortellmini",
  kind: "paper",
  title: "torteLLMini",
  subtitle: "A family of handmade Italian LLMs",
  venue: "NVIDIA OpenHackathon @ CINECA · Report",
  summary: "Technical report on torteLLMini: Italian pre-training, mid-training, and SFT data pipelines, 16k BPE tokenizer ablations, 300M GQA architecture, and 8×B300 throughput optimizations.",
  date: datetime(year: 2026, month: 10, day: 29),
  lang: "en-GB",
  authors: ("Leonardo Bertolani", "Pietro Carrucciu", "Samuele Tondelli"),
  fields: (
    ("Mentors", "Marina Iuliana Aur (Post-training @ Minerva), Marco Morini (PhD @ AImageLab), Andrea Pilzer (Solution Architect @ NVIDIA)"),
  ),
  image: "/assets/papers/tortellmini/figures/data-funnel.png",
  palette: "craken",
  heading-offset: 1,
  asset-base: "/assets/papers/tortellmini/",
  pdf-template: "native",
  draft: false,
  auto-pdf: true,
  links: (
    code: "https://github.com/SamueleTondelli/pavullmo",
    dataset: "https://huggingface.co/datasets/TorteLLM/fw2-hq-filtered",
  ),
)

#let body = include "report.typ"
