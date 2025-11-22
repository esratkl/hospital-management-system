import { useState, useEffect } from 'react';
import { useAuth } from '../context/AuthContext';
import { appointmentsAPI } from '../services/api';
import './DoctorDashboard.css';

function DoctorDashboard() {
    const { user, logout } = useAuth();
    const [appointments, setAppointments] = useState([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState('');

    useEffect(() => {
        loadAppointments();
    }, []);

    const loadAppointments = async () => {
        try {
            const response = await appointmentsAPI.getAll();
            setAppointments(response.data);
            setLoading(false);
        } catch (err) {
            setError('Randevular yüklenemedi');
            setLoading(false);
        }
    };

    const getStatusColor = (status) => {
        const colors = {
            pending: '#ffc107',
            confirmed: '#28a745',
            cancelled: '#dc3545',
            completed: '#17a2b8',
        };
        return colors[status] || '#6c757d';
    };

    return (
        <div className="dashboard-container">
            <nav className="dashboard-nav">
                <h1>Doktor Paneli</h1>
                <div className="nav-right">
                    <span>Dr. {user.name}</span>
                    <button onClick={logout} className="btn-logout">Çıkış</button>
                </div>
            </nav>

            <div className="dashboard-content">
                {error && <div className="error-message">{error}</div>}

                <div className="stats-grid">
                    <div className="stat-card">
                        <h3>Toplam Randevu</h3>
                        <p className="stat-number">{appointments.length}</p>
                    </div>
                    <div className="stat-card">
                        <h3>Bekleyen</h3>
                        <p className="stat-number">
                            {appointments.filter(a => a.status === 'pending').length}
                        </p>
                    </div>
                    <div className="stat-card">
                        <h3>Onaylanan</h3>
                        <p className="stat-number">
                            {appointments.filter(a => a.status === 'confirmed').length}
                        </p>
                    </div>
                    <div className="stat-card">
                        <h3>Tamamlanan</h3>
                        <p className="stat-number">
                            {appointments.filter(a => a.status === 'completed').length}
                        </p>
                    </div>
                </div>

                <div className="card">
                    <h2>Randevularım</h2>

                    {loading ? (
                        <p className="loading">Yükleniyor...</p>
                    ) : appointments.length === 0 ? (
                        <p className="no-data">Henüz randevunuz yok</p>
                    ) : (
                        <div className="appointments-table">
                            <table>
                                <thead>
                                    <tr>
                                        <th>Hasta</th>
                                        <th>Telefon</th>
                                        <th>Tarih</th>
                                        <th>Saat</th>
                                        <th>Durum</th>
                                    </tr>
                                </thead>
                                <tbody>
                                    {appointments.map((apt) => (
                                        <tr key={apt.id}>
                                            <td>
                                                <div className="patient-info">
                                                    <strong>{apt.patient.name}</strong>
                                                    <small>{apt.patient.email}</small>
                                                </div>
                                            </td>
                                            <td>{apt.patient.phone}</td>
                                            <td>{apt.date}</td>
                                            <td>{apt.start_time} - {apt.end_time}</td>
                                            <td>
                                                <span
                                                    className="status-badge"
                                                    style={{ backgroundColor: getStatusColor(apt.status) }}
                                                >
                                                    {apt.status}
                                                </span>
                                            </td>
                                        </tr>
                                    ))}
                                </tbody>
                            </table>
                        </div>
                    )}
                </div>
            </div>
        </div>
    );
}

export default DoctorDashboard;
