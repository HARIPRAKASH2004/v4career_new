
const axios = require('axios');

async function testSignup() {
    try {
        const res = await axios.post('http://localhost:5000/api/auth/signup-initial', {
            name: 'Test User',
            email: 'test@example.com',
            phone: '1234567890',
            password: 'password123'
        });
        console.log('Success:', res.data);
    } catch (err) {
        console.error('Error:', err.response ? err.response.data : err.message);
    }
}

testSignup();
