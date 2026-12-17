"use strict";

const presentation = document.querySelector("#presentation");
const stage = document.querySelector("#slides");
const slides = Array.from(stage.querySelectorAll(".slide"));
const signatures = document.querySelector("#institutional-signatures");
const controls = document.querySelector(".controls");
const index = document.querySelector("#slide-index");
const count = document.querySelector("#slide-count");
const announcement = document.querySelector("#announcement");
const previous = document.querySelector("#previous-slide");
const next = document.querySelector("#next-slide");
const fullscreen = document.querySelector("#fullscreen");
const photo = document.querySelector("#demo-photo");
const video = document.querySelector("#demo-video");
const videoFile = document.querySelector("#video-file");
const chooseVideo = document.querySelector("#choose-video");
const videoLabel = document.querySelector("#demo-label");
const titles = slides.map((slide, position) => (
  position === 0 ? "Abertura" : slide.querySelector("h2").textContent
));
let current = -1;
let videoUrl;

function formatNumber(number) {
  return String(number).padStart(2, "0");
}

slides.forEach((slide) => {
  const marks = signatures.content.cloneNode(true);
  if (slide.classList.contains("slide--dark")) {
    marks.querySelectorAll("img").forEach((mark) => {
      mark.src = mark.dataset.negativeSrc;
    });
  }
  slide.append(marks);
});

titles.forEach((title, position) => {
  index.add(new Option(`${formatNumber(position + 1)} · ${title}`, position));
});

function showSlide(position) {
  const target = Math.max(0, Math.min(slides.length - 1, position));
  if (target === current) return;

  stage.querySelectorAll("video").forEach((media) => media.pause());
  current = target;
  slides.forEach((slide, slideIndex) => {
    const active = slideIndex === current;
    slide.hidden = !active;
    slide.classList.toggle("is-active", active);
  });
  slides[current].scrollTop = 0;
  if (!window.matchMedia("(prefers-reduced-motion: reduce)").matches) {
    slides[current].querySelectorAll("video[autoplay]").forEach((media) => {
      media.play().catch(() => {});
    });
  }

  index.value = String(current);
  count.textContent = `${formatNumber(current + 1)} / ${formatNumber(slides.length)}`;
  previous.disabled = current === 0;
  next.disabled = current === slides.length - 1;
  announcement.textContent = `Slide ${current + 1} de ${slides.length}: ${titles[current]}`;
  window.defesaLabs?.onSlideChange(slides[current]);
}

const partButtons = document.querySelectorAll(".parts button");
const partMarkers = document.querySelectorAll(".marker[data-part]");
partButtons.forEach((button) => {
  button.addEventListener("click", () => {
    const selected = button.getAttribute("aria-pressed") === "false" ? button.dataset.part : "";
    partButtons.forEach((part) => part.setAttribute("aria-pressed", String(part.dataset.part === selected)));
    partMarkers.forEach((marker) => marker.classList.toggle("is-highlighted", marker.dataset.part === selected));
  });
});

function followHash() {
  const match = location.hash.match(/^#(\d{1,2})$/);
  showSlide(match ? Number(match[1]) - 1 : 0);
}

function goTo(position) {
  showSlide(position);
  const hash = `#${formatNumber(current + 1)}`;
  if (location.hash !== hash) location.hash = hash;
}

async function toggleFullscreen() {
  try {
    if (document.fullscreenElement) {
      await document.exitFullscreen();
    } else {
      await presentation.requestFullscreen();
    }
  } catch {
    announcement.textContent = "Tela cheia indisponível neste navegador.";
  }
}

previous.addEventListener("click", () => goTo(current - 1));
next.addEventListener("click", () => goTo(current + 1));
index.addEventListener("change", () => {
  goTo(Number(index.value));
  stage.focus({ preventScroll: true });
});
window.addEventListener("hashchange", followHash);
fullscreen.addEventListener("click", toggleFullscreen);
document.addEventListener("fullscreenchange", () => {
  const active = document.fullscreenElement === presentation;
  fullscreen.setAttribute("aria-pressed", String(active));
  fullscreen.setAttribute("aria-label", active ? "Sair da tela cheia" : "Tela cheia");
});

document.addEventListener("keydown", (event) => {
  const element = event.target;
  if (event.defaultPrevented || event.altKey || event.ctrlKey || event.metaKey ||
      !(element instanceof Element) || element.closest("video, input, select, textarea, [contenteditable]")) {
    return;
  }

  const key = event.key;
  if (key.toLowerCase() === "f" && !fullscreen.hidden) {
    event.preventDefault();
    if (!event.repeat) toggleFullscreen();
    return;
  }
  if (key === " " && element.closest("button, a")) return;

  const destinations = {
    ArrowRight: current + 1,
    PageDown: current + 1,
    " ": current + 1,
    ArrowLeft: current - 1,
    PageUp: current - 1,
    Home: 0,
    End: slides.length - 1,
  };
  if (!Object.hasOwn(destinations, key)) return;
  event.preventDefault();
  goTo(destinations[key]);
});

chooseVideo.addEventListener("click", () => videoFile.click());

videoFile.addEventListener("change", () => {
  const file = videoFile.files[0];
  if (!file) return;

  video.pause();
  if (videoUrl) URL.revokeObjectURL(videoUrl);
  videoUrl = URL.createObjectURL(file);
  video.src = videoUrl;
  videoFile.value = "";
  videoLabel.textContent = "Carregando vídeo…";
});

video.addEventListener("loadedmetadata", () => {
  photo.hidden = true;
  video.hidden = false;
  videoLabel.textContent = "Vídeo demonstrativo";
  chooseVideo.textContent = "Trocar vídeo";
  if (!video.closest(".slide").hidden && document.activeElement === chooseVideo) {
    video.focus();
  }
});

video.addEventListener("error", () => {
  if (!videoUrl) return;
  if (document.activeElement === video) chooseVideo.focus();
  photo.hidden = false;
  video.hidden = true;
  videoLabel.textContent = "O navegador não conseguiu abrir o vídeo. Tente outro MP4 ou WebM.";
  chooseVideo.textContent = "Carregar vídeo local";
});

window.addEventListener("pagehide", (event) => {
  if (!event.persisted && videoUrl) URL.revokeObjectURL(videoUrl);
});

followHash();
fullscreen.hidden = !document.fullscreenEnabled;
chooseVideo.hidden = false;
controls.hidden = false;
presentation.classList.add("is-ready");
