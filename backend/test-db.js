const db = require('./config/db');

async function testConnection() {
    try {
        const [result] = await db.query('SELECT NOW() AS waktu');
        console.log('Koneksi Aiven berhasil!');
        console.log(result);
    } catch (error) {
        console.error('Koneksi gagal:', error.message);
    } finally {
        await db.end();
    }
}

testConnection();