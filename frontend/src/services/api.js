import axios from 'axios';

const API_URL = 'http://localhost:3000';

const api = axios.create({
    baseURL: API_URL,
    headers: {
        'Content-Type': 'application/json',
    },
});

// Request interceptor to add JWT token
api.interceptors.request.use(
    (config) => {
        const token = localStorage.getItem('token');
        if (token) {
            config.headers.Authorization = `Bearer ${token}`;
        }
        return config;
    },
    (error) => Promise.reject(error)
);

// Response interceptor for error handling
api.interceptors.response.use(
    (response) => response,
    (error) => {
        if (error.response?.status === 401) {
            localStorage.removeItem('token');
            localStorage.removeItem('user');
            window.location.href = '/login';
        }
        return Promise.reject(error);
    }
);

// Auth API
export const authAPI = {
    login: (email, password) => api.post('/login', { email, password }),
    register: (userData) => api.post('/register', { user: userData }),
    getProfile: () => api.get('/profile'),
};

// Doctors API
export const doctorsAPI = {
    getAll: () => api.get('/doctors'),
    getAvailable: (id) => api.get(`/doctors/${id}/available`),
};

// Appointments API
export const appointmentsAPI = {
    create: (appointmentData) => api.post('/appointments', appointmentData),
    getAll: () => api.get('/appointments'),
};

// Admin API
export const adminAPI = {
    getUsers: () => api.get('/admin/users'),
    getAppointments: () => api.get('/admin/appointments'),
    getReports: () => api.get('/admin/reports'),
};

export default api;
