import { useEffect, useState } from 'react';

export default function PhotoGallery({ userId }) {
    const [photos, setPhotos] = useState([]);
    const [loading, setLoading] = useState(true);
    const [error, setError] = useState(null);

    useEffect(() => {
        setLoading(true);
        fetch(`/api/user/${userId}/photos`)
            .then(res => {
                if (!res.ok) throw new Error('Failed to load photos');
                return res.json();
            })
            .then(data => { setPhotos(data.photos || []); setLoading(false); })
            .catch(err => { setError(err.message); setLoading(false); });
    }, [userId]);

    if (loading) return <div className="card loading">⏳ Loading photos...</div>;
    if (error) return <div className="card error">❌ {error}</div>;

    return (
        <div className="card photo-gallery">
            <h2>🖼️ Photo Gallery</h2>
            {photos.length === 0 ? (
                <p className="no-photos">📋 No photos found for this user</p>
            ) : (
                <div className="photo-grid">
                    {photos.map((photo, idx) => (
                        <div key={idx} className="photo-item">
                            <img
                                src={photo.url}
                                alt={photo.name}
                                onError={(e) => e.target.src = 'data:image/svg+xml,%3Csvg xmlns="http://www.w3.org/2000/svg" width="200" height="200"%3E%3Crect fill="%23ddd" width="200" height="200"/%3E%3Ctext x="50%25" y="50%25" text-anchor="middle" dy=".3em" fill="%23999" font-family="Arial" font-size="14"%3EImage%3C/text%3E%3C/svg%3E'}
                            />
                            <p className="photo-name">{photo.name}</p>
                        </div>
                    ))}
                </div>
            )}
        </div>
    );
}
