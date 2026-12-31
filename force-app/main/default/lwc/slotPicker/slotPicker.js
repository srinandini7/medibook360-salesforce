import { LightningElement, api, wire } from 'lwc';
import { FlowAttributeChangeEvent } from 'lightning/flowSupport';
import getAvailableSlots from '@salesforce/apex/SlotService.getAvailableSlots';

const EMPTY_MESSAGE = 'No slots — the doctor is not available on this day';
const MAX_DAYS_AHEAD = 30;
const VALID_MODES = ['flow', 'readonly'];

function toIsoDate(dateObj) {
    const y = dateObj.getFullYear();
    const m = String(dateObj.getMonth() + 1).padStart(2, '0');
    const d = String(dateObj.getDate()).padStart(2, '0');
    return `${y}-${m}-${d}`;
}

export default class SlotPicker extends LightningElement {
    @api recordId;
    @api appointmentType;
    @api selectedSlotStart;

    _doctorId;
    _mode = 'flow';
    targetDate;
    minDate;
    maxDate;

    allSlots = [];
    selectedPeriod = '';
    isLoading = false;
    errorMessage = '';
    emptyMessage = EMPTY_MESSAGE;

    constructor() {
        super();
        const today = new Date();
        today.setHours(0, 0, 0, 0);
        const max = new Date(today);
        max.setDate(max.getDate() + MAX_DAYS_AHEAD);
        this.minDate = toIsoDate(today);
        this.maxDate = toIsoDate(max);
        this.targetDate = this.minDate;
    }

    @api
    get doctorId() {
        return this._doctorId;
    }
    set doctorId(value) {
        if (this._doctorId !== value) {
            this._doctorId = value;
            this.clearSelection();
        }
    }

    @api
    get mode() {
        return this._mode;
    }
    set mode(value) {
        this._mode = VALID_MODES.includes(value) ? value : 'flow';
    }

    get effectiveDoctorId() {
        return this._doctorId || this.recordId || null;
    }

    get effectiveAppointmentType() {
        return this.appointmentType || 'New';
    }

    get isReadOnly() {
        return this._mode === 'readonly';
    }

    get hasInvalidInput() {
        return !this.effectiveDoctorId;
    }

    get showEmptyState() {
        return !this.isLoading && !this.errorMessage && !this.hasInvalidInput && this.filteredSlots.length === 0;
    }

    get isPrevDisabled() {
        return this.targetDate <= this.minDate;
    }

    get isNextDisabled() {
        return this.targetDate >= this.maxDate;
    }

    get formattedDate() {
        if (!this.targetDate) {
            return '';
        }
        const [y, m, d] = this.targetDate.split('-').map(Number);
        const dt = new Date(y, m - 1, d);
        return dt.toLocaleDateString(undefined, { weekday: 'short', year: 'numeric', month: 'short', day: 'numeric' });
    }

    get formattedSelectedSlot() {
        if (!this.selectedSlotStart) {
            return '';
        }
        const dt = new Date(this.selectedSlotStart);
        return Number.isNaN(dt.getTime())
            ? String(this.selectedSlotStart)
            : dt.toLocaleString(undefined, { weekday: 'short', month: 'short', day: 'numeric', hour: 'numeric', minute: '2-digit' });
    }

    get morningClass() {
        return `period-btn${this.selectedPeriod === 'Morning' ? ' period-btn-active' : ''}`;
    }

    get afternoonClass() {
        return `period-btn${this.selectedPeriod === 'Afternoon' ? ' period-btn-active' : ''}`;
    }

    get eveningClass() {
        return `period-btn${this.selectedPeriod === 'Evening' ? ' period-btn-active' : ''}`;
    }

    get morningPressed() {
        return String(this.selectedPeriod === 'Morning');
    }

    get afternoonPressed() {
        return String(this.selectedPeriod === 'Afternoon');
    }

    get eveningPressed() {
        return String(this.selectedPeriod === 'Evening');
    }

    get filteredSlots() {
        const list = this.selectedPeriod
            ? this.allSlots.filter((s) => s.period === this.selectedPeriod)
            : this.allSlots;
        return list.map((s) => {
            const isSelected = this.selectedSlotStart === s.slotStart;
            return {
                ...s,
                isSelected,
                ariaPressed: String(isSelected),
                cssClass: `slot-btn${isSelected ? ' slot-btn-selected' : ''}${this.isReadOnly ? ' slot-btn-readonly' : ''}`
            };
        });
    }

    @wire(getAvailableSlots, {
        doctorId: '$effectiveDoctorId',
        targetDate: '$targetDate',
        appointmentType: '$effectiveAppointmentType'
    })
    wiredSlots({ data, error }) {
        this.isLoading = false;
        if (data) {
            this.allSlots = data;
            this.errorMessage = '';
        } else if (error) {
            this.allSlots = [];
            this.errorMessage = error?.body?.message || 'Unable to load available slots. Please try again.';
        }
    }

    handlePrevDay() {
        if (this.isPrevDisabled) {
            return;
        }
        this.shiftDate(-1);
    }

    handleNextDay() {
        if (this.isNextDisabled) {
            return;
        }
        this.shiftDate(1);
    }

    shiftDate(delta) {
        const [y, m, d] = this.targetDate.split('-').map(Number);
        const dt = new Date(y, m - 1, d);
        dt.setDate(dt.getDate() + delta);
        this.targetDate = toIsoDate(dt);
        this.isLoading = true;
        this.clearSelection();
    }

    handlePeriodFilter(event) {
        const period = event.currentTarget.dataset.period;
        this.selectedPeriod = this.selectedPeriod === period ? '' : period;
    }

    handleSlotClick(event) {
        if (this.isReadOnly) {
            return;
        }
        const slotValue = event.currentTarget.dataset.slotStart;
        this.selectedSlotStart = slotValue;
        this.dispatchEvent(new FlowAttributeChangeEvent('selectedSlotStart', slotValue));
    }

    clearSelection() {
        if (this.selectedSlotStart) {
            this.selectedSlotStart = null;
            this.dispatchEvent(new FlowAttributeChangeEvent('selectedSlotStart', null));
        }
    }

    @api
    validate() {
        if (this.isReadOnly) {
            return { isValid: true };
        }
        if (this.hasInvalidInput) {
            return { isValid: false, errorMessage: 'A valid doctor must be provided before selecting a slot.' };
        }
        if (!this.selectedSlotStart) {
            return { isValid: false, errorMessage: 'Please select an appointment slot before continuing.' };
        }
        return { isValid: true };
    }
}
