import { useState, useEffect } from 'react';
import { useAuth } from '../context/AuthContext';
import { adminAPI } from '../services/api';
import './AdminDashboard.css';

function AdminDashboard() {
    const { user, logout } = useAuth();
    const [activeTab, setActiveTab] = useState('users');
    const [users, setUsers] = useState([]);
    const [reports, setReports] = useState(null);
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');

    useEffect(() => {
        if (activeTab === 'users') {
            loadUsers();
        } else if (activeTab === 'reports') {
            loadReports();
        }
    }, [activeTab]);

    const loadUsers = async () => {
        setLoading(true);
        try {
            const response = await adminAPI.getUsers();
            setUsers(response.data);
        } catch (err) {
            setError('Kullanıcılar yüklenemedi');
        }
        setLoading(false);
    };

    const loadReports = async () => {
        setLoading(true);
        try {
            const response = await adminAPI.getReports();
            setReports(response.data);
        } catch (err) {
            setError('Raporlar yüklenemedi');
        }
        setLoading(false);
    };

    return (
        <div className="dashboard-container">
            <nav className="dashboard-nav">
                <h1>Admin Paneli</h1>
                <div className="nav-right">
                    <span>{user.name}</span>
                    <button onClick={logout} className="btn-logout">Çıkış</button>
                </div>
            </nav>

            <div className="dashboard-content">
                {error && <div className="error-message">{error}</div>}

                <div className="tabs">
                    <button
                        className={`tab ${activeTab === 'users' ? 'active' : ''}`}
                        onClick={() => setActiveTab('users')}
                    >
                        Kullanıcılar
                    </button>
                    <button
                        className={`tab ${activeTab === 'reports' ? 'active' : ''}`}
                        onClick={() => setActiveTab('reports')}
                    >
                        Raporlar
                    </button>
                </div>

                {loading ? (
                    <p className="loading">Yükleniyor...</p>
                ) : (
                    <>
                        {activeTab === 'users' && (
                            <div className="card">
                                <h2>Kullanıcı Listesi</h2>
                                <div className="users-table">
                                    <table>
                                        <thead>
                                            <tr>
                                                <th>ID</th>
                                                <th>Ad</th>
                                                <th>Email</th>
                                                <th>Rol</th>
                                                <th>Kayıt Tarihi</th>
                                            </tr>
                                        </thead>
                                        <tbody>
                                            {users.map((u) => (
                                                <tr key={u.id}>
                                                    <td>{u.id}</td>
                                                    <td>{u.name}</td>
                                                    <td>{u.email}</td>
                                                    <td>
                                                        <span className={`role-badge role-${u.role}`}>
                                                            {u.role}
                                                        </span>
                                                    </td>
                                                    <td>{new Date(u.created_at).toLocaleDateString('tr-TR')}</td>
                                                </tr>
                                            ))}
                                        </tbody>
                                    </table>
                                </div>
                            </div>
                        )}

                        {activeTab === 'reports' && reports && (
                            <div className="reports-container">
                                <div className="stats-grid">
                                    <div className="stat-card">
                                        <h3>Toplam Randevu</h3>
                                        <p className="stat-number">{reports.total_appointments}</p>
                                    </div>
                                    <div className="stat-card">
                                        <h3>Bekleyen</h3>
                                        <p className="stat-number">{reports.status_breakdown.pending}</p>
                                    </div>
                                    <div className="stat-card">
                                        <h3>Onaylanan</h3>
                                        <p className="stat-number">{reports.status_breakdown.confirmed}</p>
                                    </div>
                                    <div className="stat-card">
                                        <h3>Tamamlanan</h3>
                                        <p className="stat-number">{reports.status_breakdown.completed}</p>
                                    </div>
                                </div>

                                <div className="card">
                                    <h2>Doktor İstatistikleri</h2>
                                    <div className="doctor-stats">
                                        {reports.doctor_statistics.map((doc) => (
                                            <div key={doc.doctor_id} className="doctor-stat-item">
                                                <div className="doctor-stat-header">
                                                    <h3>{doc.doctor_name}</h3>
                                                    <span className="branch-badge">{doc.branch}</span>
                                                </div>
                                                <div className="doctor-stat-details">
                                                    <div className="stat-item">
                                                        <span className="stat-label">Toplam:</span>
                                                        <span className="stat-value">{doc.total_appointments}</span>
                                                    </div>
                                                    <div className="stat-item">
                                                        <span className="stat-label">Bekleyen:</span>
                                                        <span className="stat-value">{doc.pending}</span>
                                                    </div>
                                                    <div className="stat-item">
                                                        <span className="stat-label">Onaylanan:</span>
                                                        <span className="stat-value">{doc.confirmed}</span>
                                                    </div>
                                                    <div className="stat-item">
                                                        <span className="stat-label">Tamamlanan:</span>
                                                        <span className="stat-value">{doc.completed}</span>
                                                    </div>
                                                </div>
                                            </div>
                                        ))}
                                    </div>
                                </div>

                                <div className="card">
                                    <h2>Günlük Randevu Grafiği (Son 7 Gün)</h2>
                                    <div className="daily-chart">
                                        {reports.daily_appointments.slice(-7).map((day) => (
                                            <div key={day.date} className="chart-bar">
                                                <div
                                                    className="bar"
                                                    style={{ height: `${Math.max(day.count * 20, 10)}px` }}
                                                >
                                                    <span className="bar-value">{day.count}</span>
                                                </div>
                                                <span className="bar-label">
                                                    {new Date(day.date).toLocaleDateString('tr-TR', {
                                                        month: 'short',
                                                        day: 'numeric'
                                                    })}
                                                </span>
                                            </div>
                                        ))}
                                    </div>
                                </div>
                            </div>
                        )}
                    </>
                )}
            </div>
        </div>
    );
}

export default AdminDashboard;
