import { useState } from 'react';
import UserProfile from './components/UserProfile';
import PhotoGallery from './components/PhotoGallery';
import './App.css';

export default function App() {
    const [userId, setUserId] = useState('');
    const [searchId, setSearchId] = useState(null);

    const handleSearch = () => {
        if (userId.trim()) setSearchId(userId.trim());
    };

    return (
        <div className="app">
            <header>
                <h1>🔐 User Info Portal</h1>
                <p>Powered by Azure App Service + Private Networking</p>
            </header>

            <div className="search-box">
                <input
                    type="number"
                    placeholder="Enter User ID..."
                    value={userId}
                    onChange={e => setUserId(e.target.value)}
                    onKeyDown={e => e.key === 'Enter' && handleSearch()}
                />
                <button onClick={handleSearch}>Search</button>
            </div>

            {searchId && (
                <div className="content">
                    <UserProfile userId={searchId} />
                    <PhotoGallery userId={searchId} />
                </div>
            )}
        </div>
    );
}