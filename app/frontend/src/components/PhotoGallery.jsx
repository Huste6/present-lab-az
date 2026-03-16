import { useEffect, useState } from 'react';

export default function PhotoGallery({ userId }) {
    const [photos, setPhotos] = useState([]);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        fetch(`/api/user/${userId}/photos`)
            .then(res => res.json())
            .then(data => { setPhotos(data.photos || []); setLoading(false); })
            .catch(() => setLoading(false));
    }, [userId]);

    if (loading) return <div className="card loading">⏳ Loading photos...</div>;
    if (!photos.length) return <div className="card">📷 No photos found for this user.</div>;

    return (
        <div className="card photo-gallery">
            <h2>🖼️ Photos</h2>
            <div className="photo-grid">
                {photos.map(photo => (
                    <div key={photo.name} className="photo-item">
                        <img
                            src={photo.url}
                            alt={photo.name}
                            onError={e => e.target.style.display = 'none'}
                        />
                    </div>
                ))}
            </div>
        </div>
    );
}