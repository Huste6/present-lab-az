import { useEffect, useState } from 'react';

export default function UserProfile({ userId }) {
    const [user, setUser] = useState(null);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState(null);

    useEffect(() => {
        setLoading(true);
        fetch(`/api/user/${userId}`)
            .then(res => {
                if (!res.ok) throw new Error('User not found');
                return res.json();
            })
            .then(data => { setUser(data); setLoading(false); })
            .catch(err => { setError(err.message); setLoading(false); });
    }, [userId]);

    if (loading) return <div className="card loading">⏳ Loading user info...</div>;
    if (error) return <div className="card error">❌ {error}</div>;

    return (
        <div className="card user-profile">
            <h2>👤 User Profile</h2>
            <table>
                <tbody>
                    <tr><td><strong>Name</strong></td><td>{user.name}</td></tr>
                    <tr><td><strong>Age</strong></td><td>{user.age}</td></tr>
                    <tr><td><strong>Phone</strong></td><td>{user.phone}</td></tr>
                    <tr><td><strong>Address</strong></td><td>{user.address}</td></tr>
                </tbody>
            </table>
        </div>
    );
}