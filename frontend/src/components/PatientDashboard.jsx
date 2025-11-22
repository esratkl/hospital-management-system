import { useState, useEffect } from 'react';
import { useAuth } from '../context/AuthContext';
import { doctorsAPI, appointmentsAPI } from '../services/api';
import './PatientDashboard.css';

function PatientDashboard() {
    const { user, logout } = useAuth();
    const [doctors, setDoctors] = useState([]);
    const [selectedDoctor, setSelectedDoctor] = useState(null);
    const [appointments, setAppointments] = useState([]);
    const [loading, setLoading] = useState(false);
    const [error, setError] = useState('');
    const [success, setSuccess] = useState('');

    // Form state
    const [appointmentDate, setAppointmentDate] = useState('');
    const [startTime, setStartTime] = useState('10:00');
    const [endTime, setEndTime] = useState('11:00');

    useEffect(() => {
        loadDoctors();
        loadAppointments();
    }, []);

    const loadDoctors = async () => {
        try {
            const response = await doctorsAPI.getAll();
            console.log('Doctors loaded:', response.data);
            setDoctors(response.data || []);
        } catch (err) {
            setError('Doktorlar yüklenemedi');
        }
    };

    const loadAppointments = async () => {
        try {
            const response = await appointmentsAPI.getAll();
            setAppointments(response.data);
        } catch (err) {
            setError('Randevular yüklenemedi');
        }
    };

    const handleBookAppointment = async (e) => {
        e.preventDefault();
        setError('');
        setSuccess('');
        setLoading(true);

        try {
            await appointmentsAPI.create({
                doctor_id: selectedDoctor.id,
                date: appointmentDate,
                start_time: startTime,
                end_time: endTime,
            });

            setSuccess('Randevu başarıyla oluşturuldu!');
            setSelectedDoctor(null);
            setAppointmentDate('');
            loadAppointments();
        } catch (err) {
            console.error('Appointment Error:', err.response?.data);
            setError(err.response?.data?.error || 'Randevu oluşturulamadı');
        }

        setLoading(false);
    };

    return (
        <div className="dashboard-container">
            <nav className="dashboard-nav">
                <h1>Hasta Paneli</h1>
                <div className="nav-right">
                    <span>Hoş geldiniz, {user.name}</span>
                    <button onClick={logout} className="btn-logout">Çıkış</button>
                </div>
            </nav>

            <div className="dashboard-content">
                {error && <div className="error-message">{error}</div>}
                {success && <div className="success-message">{success}</div>}

                <div className="dashboard-grid">
                    {/* Doktor Listesi */}
                    <div className="card">
                        <h2>Doktorlar</h2>
                        <div className="doctors-list">
                            {doctors.map((doctor) => (
                                <div
                                    key={doctor.id}
                                    className={`doctor-item ${selectedDoctor?.id === doctor.id ? 'selected' : ''}`}
                                    onClick={() => setSelectedDoctor(doctor)}
                                >
                                    <h3>{doctor.name}</h3>
                                    <p className="doctor-branch">{doctor.branch}</p>
                                </div>
                            ))}
                        </div>
                    </div>

                    {/* Randevu Formu */}
                    {selectedDoctor && (
                        <div className="card">
                            <h2>Randevu Al - {selectedDoctor.name}</h2>
                            <form onSubmit={handleBookAppointment}>
                                <div className="form-group">
                                    <label>Tarih</label>
                                    <input
                                        type="date"
                                        value={appointmentDate}
                                        onChange={(e) => setAppointmentDate(e.target.value)}
                                        min={new Date().toISOString().split('T')[0]}
                                        required
                                    />
                                </div>

                                <div className="form-row">
                                    <div className="form-group">
                                        <label>Başlangıç Saati</label>
                                        <input
                                            type="time"
                                            value={startTime}
                                            onChange={(e) => setStartTime(e.target.value)}
                                            required
                                        />
                                    </div>

                                    <div className="form-group">
                                        <label>Bitiş Saati</label>
                                        <input
                                            type="time"
                                            value={endTime}
                                            onChange={(e) => setEndTime(e.target.value)}
                                            required
                                        />
                                    </div>
                                </div>

                                <button type="submit" disabled={loading} className="btn-primary">
                                    {loading ? 'Oluşturuluyor...' : 'Randevu Oluştur'}
                                </button>
                            </form>
                        </div>
                    )}

                    {/* Randevularım */}
                    <div className="card full-width">
                        <h2>Randevularım</h2>
                        <div className="appointments-list">
                            {appointments.length === 0 ? (
                                <p className="no-data">Henüz randevunuz yok</p>
                            ) : (
                                appointments.map((apt) => (
                                    <div key={apt.id} className="appointment-item">
                                        <div className="appointment-info">
                                            <h3>Dr. {apt.doctor.name}</h3>
                                            <p>{apt.doctor.branch}</p>
                                        </div>
                                        <div className="appointment-details">
                                            <p><strong>Tarih:</strong> {apt.date}</p>
                                            <p><strong>Saat:</strong> {apt.start_time} - {apt.end_time}</p>
                                            <span className={`status-badge status-${apt.status}`}>
                                                {apt.status}
                                            </span>
                                        </div>
                                    </div>
                                ))
                            )}
                        </div>
                    </div>
                </div>
            </div>
        </div>
    );
}

export default PatientDashboard;
