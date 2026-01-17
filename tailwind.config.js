/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./resources/views/**/*.blade.php",
    "./resources/js/**/*.{js,jsx,vue}",
  ],
  theme: {
    extend: {},
  },
  plugins: [],
  // Optimize for development
  safelist: [],
}
