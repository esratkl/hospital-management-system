import { useAuth } from '../context/AuthContext';
import { useNavigate } from 'react-router-dom';

export default function Dashboard() {
    const { user, logout } = useAuth();
    const navigate = useNavigate();

    const handleLogout = async () => {
        await logout();
        navigate('/login');
    };

    if (!user) return <div>Loading...</div>;

    return (
        <div className="min-h-screen bg-gray-900 text-white">
            <nav className="bg-gray-800 p-4 shadow-md flex justify-between items-center">
                <h1 className="text-xl font-bold text-blue-400">Hospital MS</h1>
                <div className="flex items-center gap-4">
                    <span>Welcome, {user.name} ({user.role})</span>
                    <button
                        onClick={handleLogout}
                        className="px-4 py-2 bg-red-600 rounded hover:bg-red-700 transition"
                    >
                        Logout
                    </button>
                </div>
            </nav>

            <main className="p-8">
                {user.role === 'patient' && <PatientView />}
                {user.role === 'doctor' && <DoctorView />}
                {user.role === 'admin' && <AdminView />}
            </main>
        </div>
    );
}

function PatientView() {
    return (
        <div className="grid gap-6 md:grid-cols-2">
            <div className="p-6 bg-gray-800 rounded-xl">
                <h2 className="text-2xl font-bold mb-4">Book Appointment</h2>
                <p className="text-gray-400">Find a doctor and book a visit.</p>
                <button className="mt-4 px-4 py-2 bg-blue-600 rounded hover:bg-blue-700">Book Now</button>
            </div>
            <div className="p-6 bg-gray-800 rounded-xl">
                <h2 className="text-2xl font-bold mb-4">My Appointments</h2>
                <p className="text-gray-400">View your upcoming and past appointments.</p>
            </div>
        </div>
    );
}

function DoctorView() {
    return (
        <div className="grid gap-6 md:grid-cols-2">
            <div className="p-6 bg-gray-800 rounded-xl">
                <h2 className="text-2xl font-bold mb-4">My Schedule</h2>
                <p className="text-gray-400">View your upcoming appointments.</p>
            </div>
            <div className="p-6 bg-gray-800 rounded-xl">
                <h2 className="text-2xl font-bold mb-4">Manage Availability</h2>
                <p className="text-gray-400">Set your working hours.</p>
            </div>
        </div>
    );
}

function AdminView() {
    return (
        <div className="grid gap-6 md:grid-cols-2">
            <div className="p-6 bg-gray-800 rounded-xl">
                <h2 className="text-2xl font-bold mb-4">User Management</h2>
                <p className="text-gray-400">Manage doctors, patients, and admins.</p>
            </div>
            <div className="p-6 bg-gray-800 rounded-xl">
                <h2 className="text-2xl font-bold mb-4">System Reports</h2>
                <p className="text-gray-400">View system statistics and logs.</p>
            </div>
        </div>
    );
}
