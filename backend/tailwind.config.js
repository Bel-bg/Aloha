import defaultTheme from 'tailwindcss/defaultTheme';
import forms from '@tailwindcss/forms';

/** @type {import('tailwindcss').Config} */
export default {
    content: [
        './vendor/laravel/framework/src/Illuminate/Pagination/resources/views/*.blade.php',
        './storage/framework/views/*.php',
        './resources/views/**/*.blade.php',
    ],

    theme: {
        extend: {
            colors: {
                creme: '#FFFAE3',
                acier: '#4F7496',
                clair: '#A0C8EC',
                teinte: '#D9E8F6',
                beige: '#E6E3D8',
                jaune: '#F7EFC0',
                encre: '#111111',
            },
            fontFamily: {
                sans: ['Poppins', ...defaultTheme.fontFamily.sans],
            },
            borderRadius: {
                panneau: '16px',
            },
            fontSize: {
                '12': '12px',
                '14': '14px',
                '16': '16px',
                '20': '20px',
                '28': '28px',
                '40': '40px',
                '72': '72px',
            },
        },
    },

    plugins: [forms],
};
