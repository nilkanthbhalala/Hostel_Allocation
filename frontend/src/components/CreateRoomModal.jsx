import { useState } from 'react';
import Modal from './Modal';
import { createRoom } from '../api/hostelApi';
import { errorMessage } from '../utils/errorMessage';
import { useToast } from './Toast';

export default function CreateRoomModal({ onClose, onCreated }) {
  const toast = useToast();
  const [hostelName, setHostelName] = useState('');
  const [floor, setFloor] = useState('');
  const [roomNumber, setRoomNumber] = useState('');
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState('');

  const submit = async (event) => {
    event.preventDefault();
    setBusy(true);
    setError('');
    try {
      const room = await createRoom({
        hostelName: hostelName.trim(),
        floor: Number(floor),
        roomNumber: roomNumber.trim(),
      });
      toast.success(`Room ${room.roomNumber} added to ${room.hostelName}; it is available for allocation.`);
      onCreated(room);
    } catch (e) {
      setError(errorMessage(e));
    } finally {
      setBusy(false);
    }
  };

  return (
    <Modal
      title="Add a hostel room"
      onClose={busy ? () => {} : onClose}
      footer={
        <>
          <button className="btn" type="button" onClick={onClose} disabled={busy}>Cancel</button>
          <button className="btn primary" type="submit" form="create-room-form" disabled={busy}>
            {busy ? 'Adding room...' : 'Add room'}
          </button>
        </>
      }
    >
      <form id="create-room-form" className="form-stack" onSubmit={submit}>
        <div className="field">
          <label htmlFor="new-room-hostel">Hostel name</label>
          <input
            id="new-room-hostel"
            type="text"
            value={hostelName}
            onChange={(event) => setHostelName(event.target.value)}
            maxLength={100}
            autoFocus
            required
          />
        </div>
        <div className="field">
          <label htmlFor="new-room-floor">Floor</label>
          <input
            id="new-room-floor"
            type="number"
            value={floor}
            onChange={(event) => setFloor(event.target.value)}
            min="0"
            step="1"
            required
          />
        </div>
        <div className="field">
          <label htmlFor="new-room-number">Room number</label>
          <input
            id="new-room-number"
            type="text"
            value={roomNumber}
            onChange={(event) => setRoomNumber(event.target.value)}
            maxLength={10}
            required
          />
          <span className="muted">Room numbers must be unique within a hostel.</span>
        </div>
        {error && <div className="inline-error" role="alert">{error}</div>}
      </form>
    </Modal>
  );
}
