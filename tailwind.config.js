/** @type {import('tailwindcss').Config} */
export default {
  content: [
    "./index.html",
    "./src/**/*.{js,ts,jsx,tsx}",
  ],
  theme: {
    extend: {
      colors: {
        // macOS 컬러 팔레트
        macos: {
          bg: '#F5F5F7',
          card: '#FFFFFF',
          border: '#D2D2D7',
          text: {
            primary: '#1D1D1F',
            secondary: '#86868B',
          },
          blue: {
            light: '#007AFF',
            DEFAULT: '#0071E3',
            dark: '#0051BA',
          },
          gray: {
            50: '#F5F5F7',
            100: '#E8E8ED',
            200: '#D2D2D7',
            300: '#B7B7BD',
            400: '#86868B',
            500: '#6E6E73',
            600: '#515154',
            700: '#3A3A3C',
            800: '#2C2C2E',
            900: '#1C1C1E',
          },
        },
      },
      fontFamily: {
        sans: [
          '-apple-system',
          'BlinkMacSystemFont',
          '"SF Pro Display"',
          '"SF Pro Text"',
          '"Segoe UI"',
          'Roboto',
          'sans-serif',
        ],
      },
      boxShadow: {
        'macos-sm': '0 2px 8px rgba(0, 0, 0, 0.04)',
        'macos-md': '0 4px 16px rgba(0, 0, 0, 0.08)',
        'macos-lg': '0 8px 32px rgba(0, 0, 0, 0.12)',
      },
      borderRadius: {
        'macos': '10px',
        'macos-lg': '14px',
      },
      animation: {
        'fade-in': 'fadeIn 0.3s ease-in-out',
        'slide-up': 'slideUp 0.3s ease-out',
      },
      keyframes: {
        fadeIn: {
          '0%': { opacity: '0' },
          '100%': { opacity: '1' },
        },
        slideUp: {
          '0%': { transform: 'translateY(10px)', opacity: '0' },
          '100%': { transform: 'translateY(0)', opacity: '1' },
        },
      },
    },
  },
  plugins: [],
}
