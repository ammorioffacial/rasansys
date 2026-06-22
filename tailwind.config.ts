import type { Config } from "tailwindcss";

const config: Config = {
  content: ["./src/**/*.{js,ts,jsx,tsx,mdx}"],
  theme: {
    extend: {
      colors: {
        // Rasan brand palette
        navy: {
          DEFAULT: "#102a4c",
          light: "#1c3f6e",
          dark: "#0b1e38",
        },
        sky: {
          DEFAULT: "#eaf4fb",
          mid: "#d8ecf8",
        },
      },
      fontFamily: {
        cairo: ["var(--font-cairo)", "sans-serif"],
      },
      borderRadius: {
        xl2: "16px",
        xl3: "24px",
      },
    },
  },
  plugins: [],
};

export default config;
