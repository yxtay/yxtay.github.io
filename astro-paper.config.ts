import { defineAstroPaperConfig } from "./src/types/config";

export default defineAstroPaperConfig({
  site: {
    url: "https://yxtay.github.io/",
    title: "YuXuan Tay",
    description: "Thoughts on Applied Data Science and Machine Learning Engineering",
    author: "YuXuan Tay",
    profile: "https://github.com/yxtay",
    ogImage: "default-og.jpg",
    lang: "en",
    timezone: "Asia/Singapore",
    dir: "ltr",
  },
  posts: {
    perPage: 10,
    perIndex: 10,
  },
  features: {
    lightAndDarkMode: true,
    dynamicOgImage: true,
    showArchives: true,
    showBackButton: true,
    editPost: {
      enabled: true,
      url: "https://github.com/yxtay/yxtay.github.io/edit/main/",
    },
    search: "pagefind",
    toc: true,
  },
  socials: [
    { name: "github",   url: "https://github.com/yxtay" },
    { name: "x",        url: "https://twitter.com/yxtay" },
    { name: "facebook", url: "https://facebook.com/yxtay" },
    { name: "linkedin", url: "https://www.linkedin.com/in/yxtay/" },
    { name: "mail",     url: "mailto:wyextay@gmail.com" },
  ],
  shareLinks: [
    { name: "x",        url: "https://x.com/intent/post?url=" },
    { name: "linkedin", url: "https://www.linkedin.com/sharing/share-offsite/?url=" },
    { name: "mail",     url: "mailto:?subject=See%20this%20post&body=" },
  ],
});
