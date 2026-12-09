window.__deferredPrompt = window.__deferredPrompt || null;

let balance = 24850.00;
let totalIncome = 32000.00;
let totalExpense = 7150.00;
let isRegistered = false;
let registeredPhone = '01712-345678';
let registeredName = 'Abidur Rahman';
let registeredPin = '12345';
let registeredOccupation = 'ছাত্র / ছাত্রী';
let registeredNominee = 'মা (রেহানা পারভীন)';
let enteredPin = '';
let enteredOtp = '';
let isBangla = false;
let isRevealed = false;
let balanceTimer = null;
let isDark = false;
let holdTimer = null;
let holdProgress = 0;
let autoFillTimeout = null;

let transactions = [
  { id: 'tx_1', type: 'send', title: 'Send Money to 01911-234567', trx: '9J73KL81', time: 'আজকে, ৮:১৫ PM', amount: -1500, fee: 0 },
  { id: 'tx_2', type: 'recharge', title: 'Mobile Recharge (Grameenphone)', trx: '9J62HQ19', time: 'আজকে, ২:৩০ PM', amount: -100, fee: 0 },
  { id: 'tx_3', type: 'add', title: 'Add Money from BRAC Bank', trx: '9J51MN44', time: 'গতকাল', amount: 5000, fee: 0 }
];

function updateClock() {
  const now = new Date();
  let h = now.getHours();
  let m = now.getMinutes();
  document.getElementById('clock-time').textContent = `${h}:${m < 10 ? '0' + m : m}`;
}
updateClock();
setInterval(updateClock, 10000);

function showToast(msg) {
  const toast = document.getElementById('toast');
  toast.textContent = msg;
  toast.style.display = 'block';
  setTimeout(() => { toast.style.display = 'none'; }, 2400);
}

function toggleTheme() {
  isDark = !isDark;
  document.body.classList.toggle('dark-mode', isDark);
  document.getElementById('prof-theme').textContent = isDark ? 'ডার্ক মোড (#121212)' : 'লাইট মোড (সফট অফ-হোয়াইট)';
  showToast(isDark ? 'ডার্ক মোড সক্রিয় (#121212)' : 'লাইট মোড সক্রিয় (সফট অফ-হোয়াইট)');
}

if ('serviceWorker' in navigator) {
  window.addEventListener('load', () => {
    navigator.serviceWorker.register('./sw.js').catch(() => {});
  });
}

let deferredPrompt = null;
window.addEventListener('beforeinstallprompt', (e) => {
  e.preventDefault();
  window.__deferredPrompt = e;
  deferredPrompt = e;
});

function triggerPwaInstall() {
  const promptEvent = window.__deferredPrompt || deferredPrompt;
  if (promptEvent) {
    promptEvent.prompt();
    promptEvent.userChoice.then((choiceResult) => {
      if (choiceResult.outcome === 'accepted') {
        showToast('🎉 অ্যাপ ইনস্টল সম্পন্ন হয়েছে!');
      }
      window.__deferredPrompt = null;
      deferredPrompt = null;
    });
  } else {

    const isIOS = /iPad|iPhone|iPod/.test(navigator.userAgent) && !window.MSStream;
    if (isIOS) {
      showToast('Safari-তে নিচে Share আইকন চাপুন এবং "Add to Home Screen" দিন।');
    } else {
      showToast('ফোনে ইনস্টল করতে ব্রাউজারের ৩-ডট (⋮) মেনু থেকে "Install App" বা "Add to Home screen" চাপুন!');
    }
  }
}

function initApp() {
  const isRegSaved = localStorage.getItem('my_cash_registered');
  if (isRegSaved === 'true') {
    isRegistered = true;
    registeredPhone = localStorage.getItem('my_cash_phone') || '01712345678';

    let cleanedStored = cleanBdPhone(registeredPhone);
    if (cleanedStored.length > 11) {
      cleanedStored = cleanedStored.substring(0, 11);
    }
    registeredPhone = cleanedStored;
    localStorage.setItem('my_cash_phone', registeredPhone);
    registeredName = localStorage.getItem('my_cash_name') || 'Abidur Rahman';
    registeredPin = localStorage.getItem('my_cash_pin') || '12345';
    registeredOccupation = localStorage.getItem('my_cash_occ') || 'ছাত্র / ছাত্রী';
    registeredNominee = localStorage.getItem('my_cash_nom') || 'মা (রেহানা পারভীন)';

    const savedBal = localStorage.getItem('my_cash_balance');
    if (savedBal !== null && !isNaN(parseFloat(savedBal))) {
      balance = Math.max(0, parseFloat(savedBal));
    }
    const savedInc = localStorage.getItem('my_cash_income');
    if (savedInc !== null && !isNaN(parseFloat(savedInc))) {
      totalIncome = Math.max(0, parseFloat(savedInc));
    }
    const savedExp = localStorage.getItem('my_cash_expense');
    if (savedExp !== null && !isNaN(parseFloat(savedExp))) {
      totalExpense = Math.max(0, parseFloat(savedExp));
    }
    const savedTx = localStorage.getItem('my_cash_transactions');
    if (savedTx) {
      try { transactions = JSON.parse(savedTx); } catch (e) {}
    }
    renderTransactions();

    document.getElementById('user-display-phone').textContent = `+88 ${registeredPhone}`;
    document.getElementById('home-name').textContent = registeredName;
    const hpSub = document.getElementById('home-phone-sub');
    if (hpSub) hpSub.textContent = registeredPhone;
    document.getElementById('home-avatar').textContent = registeredName[0].toUpperCase();
    document.getElementById('prof-name').textContent = registeredName;
    document.getElementById('prof-phone').textContent = `+88 ${registeredPhone}`;
    document.getElementById('prof-avatar').textContent = registeredName[0].toUpperCase();
    document.getElementById('prof-occ').textContent = registeredOccupation;
    document.getElementById('prof-nom').textContent = registeredNominee;
    document.getElementById('qr-user-name').textContent = registeredName;
    document.getElementById('qr-user-phone').textContent = `+88 ${registeredPhone}`;
    document.getElementById('acc-main-phone').textContent = `+88 ${registeredPhone} • সক্রিয়`;

    document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
    document.getElementById('screen-login').classList.add('active');
    clearPin();
  } else {

    document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
    document.getElementById('screen-reg').classList.add('active');
    proceedToStep(1);
    onPhoneInputChanged();
  }
}

function skipToLoginIfRegistered() {
  const savedReg = localStorage.getItem('my_cash_registered') === 'true';
  if (!isRegistered || !savedReg) {
    showToast('⚠️ রেজিস্ট্রেশন ছাড়া লগ ইন করা যাবে না! প্রথমে নিবন্ধন সম্পন্ন করুন।');
    return;
  }
  document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
  document.getElementById('screen-login').classList.add('active');
  clearPin();
}

let otpCountdownTimer = null;
let otpSecondsLeft = 119;

function startOtpTimer() {
  clearInterval(otpCountdownTimer);
  otpSecondsLeft = 119;
  updateOtpTimerDisplay();
  otpCountdownTimer = setInterval(() => {
    otpSecondsLeft--;
    if (otpSecondsLeft <= 0) {
      clearInterval(otpCountdownTimer);
      const el = document.getElementById('otp-timer-lbl');
      if (el) el.textContent = '০০:০০';
    } else {
      updateOtpTimerDisplay();
    }
  }, 1000);
}

function updateOtpTimerDisplay() {
  const m = Math.floor(otpSecondsLeft / 60);
  const s = otpSecondsLeft % 60;
  const mStr = m < 10 ? '0' + m : m;
  const sStr = s < 10 ? '0' + s : s;
  const el = document.getElementById('otp-timer-lbl');
  if (el) el.textContent = `${mStr}:${sStr}`;
}

function playSmsTone() {
  try {
    const AudioContext = window.AudioContext || window.webkitAudioContext;
    if (!AudioContext) return;
    const ctx = new AudioContext();
    const playNote = (freq, start, duration) => {
      const osc = ctx.createOscillator();
      const gain = ctx.createGain();
      osc.type = 'sine';
      osc.frequency.setValueAtTime(freq, ctx.currentTime + start);
      gain.gain.setValueAtTime(0.12, ctx.currentTime + start);
      gain.gain.exponentialRampToValueAtTime(0.001, ctx.currentTime + start + duration);
      osc.connect(gain);
      gain.connect(ctx.destination);
      osc.start(ctx.currentTime + start);
      osc.stop(ctx.currentTime + start + duration);
    };
    playNote(659.25, 0, 0.14);
    playNote(880, 0.12, 0.25);
  } catch(e) {}
}

const BD_OPERATORS = {
  'Grameenphone': { name: 'গ্রামীণফোন (Grameenphone)', prefixes: ['017', '013'] },
  'Robi': { name: 'রবি (Robi)', prefixes: ['018'] },
  'Banglalink': { name: 'বাংলালিংক (Banglalink)', prefixes: ['019', '014'] },
  'Airtel': { name: 'এয়ারটেল (Airtel)', prefixes: ['016'] },
  'Teletalk': { name: 'টেলিটক (Teletalk)', prefixes: ['015'] }
};

function cleanBdPhone(raw) {
  if (!raw) return '';
  let num = raw.replace(/\D/g, '');
  if (num.startsWith('8801') && num.length === 13) num = num.substring(2);
  return num;
}

function isValidBdPhone(raw) {
  const num = cleanBdPhone(raw);
  return num.length === 11 && /^01[3-9]\d{8}$/.test(num);
}

function detectOperatorFromPhone(phone) {
  const num = cleanBdPhone(phone);
  if (num.length >= 3) {
    const p3 = num.substring(0, 3);
    for (const [opKey, opData] of Object.entries(BD_OPERATORS)) {
      if (opData.prefixes.includes(p3)) {
        return opKey;
      }
    }
  }
  return null;
}

function onPhoneInputChanged() {
  const input = document.getElementById('reg-phone');
  if (!input) return;

  let cleanNum = input.value.replace(/\D/g, '');
  if (cleanNum.length > 11) {
    cleanNum = cleanNum.substring(0, 11);
  }
  input.value = cleanNum;

  const badge = document.getElementById('sim-detect-badge');
  const opSelect = document.getElementById('reg-operator');
  const mismatchAlert = document.getElementById('sim-operator-mismatch-alert');
  const counter = document.getElementById('reg-phone-counter');

  if (counter) {
    if (cleanNum.length === 11) {
      counter.innerHTML = `<span style="color: var(--income); font-weight: 700;">১১/১১ সংখ্যা ✓</span>`;
    } else {
      counter.textContent = `${cleanNum.length}/১১ সংখ্যা`;
    }
  }

  if (cleanNum.length >= 3) {
    const detected = detectOperatorFromPhone(cleanNum);
    if (detected) {

      if (opSelect) opSelect.value = detected;
      if (badge) {
        badge.style.display = 'flex';
        badge.style.color = 'var(--primary)';
        badge.innerHTML = `<i class="fa-solid fa-sim-card"></i> <span><b>${BD_OPERATORS[detected].name}</b> সিম অটো-ডিটেক্ট হয়েছে ✓</span>`;
      }
      if (mismatchAlert) mismatchAlert.style.display = 'none';
      if (opSelect) opSelect.style.borderColor = 'var(--card-border)';
      input.style.borderColor = 'var(--card-border)';
    } else {
      if (badge) {
        badge.style.display = 'flex';
        badge.style.color = 'var(--warning)';
        badge.innerHTML = `<i class="fa-solid fa-triangle-exclamation"></i> <span>অপরিচিত প্রিফিক্স (${cleanNum.substring(0, 3)})! ০১৭/০১৩, ০১৮, ০১৯/০১৪, ০১৬ বা ০১৫ দিন</span>`;
      }
    }
  } else {
    if (badge) {
      badge.style.display = 'flex';
      badge.style.color = 'var(--text-muted)';
      badge.innerHTML = `<i class="fa-solid fa-sim-card"></i> <span>নম্বর লিখলে সিম অপারেটর স্বয়ংক্রিয়ভাবে শনাক্ত হবে</span>`;
    }
    if (mismatchAlert) mismatchAlert.style.display = 'none';
  }
}

function onOperatorDropdownChanged() {
  validatePhoneAndOperator(false);
}

function validatePhoneAndOperator(showToastAlert = true) {
  const input = document.getElementById('reg-phone');
  if (!input) return false;
  const cleanNum = cleanBdPhone(input.value);
  const opSelect = document.getElementById('reg-operator');
  const selectedOp = opSelect ? opSelect.value : 'Grameenphone';
  const mismatchAlert = document.getElementById('sim-operator-mismatch-alert');
  const mismatchText = document.getElementById('sim-mismatch-text');

  if (cleanNum.length !== 11) {
    if (showToastAlert) showToast('মোবাইল নম্বর অবশ্যই ঠিক ১১ সংখ্যা হতে হবে (যেমন: 01XXXXXXXXX)!');
    input.focus();
    return false;
  }

  if (!/^01[3-9]\d{8}$/.test(cleanNum)) {
    if (showToastAlert) showToast('সঠিক ১১ সংখ্যার বাংলাদেশি মোবাইল নম্বর দিন (০১৩-০১৯ দিয়ে শুরু)!');
    input.focus();
    return false;
  }

  const detected = detectOperatorFromPhone(cleanNum);
  if (!detected) {
    const msg = `অবৈধ প্রিফিক্স (${cleanNum.substring(0, 3)})! ০১৭/০১৩ গ্রামীণফোন, ০১৮ রবি, ০১৯/০১৪ বাংলালিংক, ০১৬ এয়ারটেল, ০১৫ টেলিটক।`;
    if (showToastAlert) showToast(msg);
    if (mismatchAlert) {
      mismatchAlert.style.display = 'block';
      mismatchText.textContent = msg;
    }
    return false;
  }

  if (detected !== selectedOp) {
    const expectedOpName = BD_OPERATORS[detected].name;
    const selectedOpName = BD_OPERATORS[selectedOp].name;
    const p3 = cleanNum.substring(0, 3);
    const msg = `সতর্কতা: ${p3} দিয়ে শুরু নম্বরটি ${expectedOpName}-এর! আপনি নির্বাচন করেছেন ${selectedOpName}। সিম অপারেটর ও নম্বর অবশ্যই এক হতে হবে।`;

    if (showToastAlert) showToast(`মোবাইল নম্বর ও অপারেটর মেলেনি! ${cleanNum} হলো ${expectedOpName}-এর সিম, ${selectedOpName} হবে না।`);
    if (mismatchAlert) {
      mismatchAlert.style.display = 'block';
      mismatchText.textContent = msg;
    }
    if (opSelect) opSelect.style.borderColor = 'var(--warning)';
    input.style.borderColor = 'var(--warning)';
    return false;
  }

  if (mismatchAlert) mismatchAlert.style.display = 'none';
  if (opSelect) opSelect.style.borderColor = 'var(--card-border)';
  input.style.borderColor = 'var(--card-border)';
  return true;
}

function proceedToStep(step) {
  if (step === 2) {
    if (!validatePhoneAndOperator(true)) {
      return;
    }
    const phone = cleanBdPhone(document.getElementById('reg-phone').value);
    registeredPhone = phone;
    const lbl = document.getElementById('otp-sent-phone-lbl');
    if (lbl) lbl.textContent = `+88 ${phone}`;

    triggerSmsOtpFlow();
  } else {
    clearInterval(otpCountdownTimer);
    const banner = document.getElementById('sms-banner');
    if (banner) banner.classList.remove('show');
  }

  for (let i = 1; i <= 5; i++) {
    const stepEl = document.getElementById(`reg-step-${i}`);
    if (stepEl) stepEl.style.display = (i === step) ? 'block' : 'none';
    const bar = document.getElementById(`bar-${i}`);
    if (bar) {
      if (i <= step) {
        bar.classList.add('active');
      } else {
        bar.classList.remove('active');
      }
    }
  }
}

function focusOtpInput() {
  const inp = document.getElementById('otp-hidden-input');
  if (inp) inp.focus();
}

function onOtpInputTyped(val) {
  val = val.replace(/\D/g, '').substring(0, 6);
  enteredOtp = val;
  const inp = document.getElementById('otp-hidden-input');
  if (inp) inp.value = val;

  for (let i = 1; i <= 6; i++) {
    const box = document.getElementById(`otp-box-${i}`);
    if (!box) continue;
    if (i <= val.length) {
      box.textContent = val[i - 1];
      box.classList.add('filled');
      box.classList.remove('active-cursor');
    } else {
      box.textContent = '-';
      box.classList.remove('filled');
      if (i === val.length + 1) {
        box.classList.add('active-cursor');
      } else {
        box.classList.remove('active-cursor');
      }
    }
  }

  if (val.length === 6) {
    onOtpFullyEntered();
  }
}

let currentGeneratedOtp = '482910';

function generateRandomOtp() {

  currentGeneratedOtp = Math.floor(100000 + Math.random() * 900000).toString();
  const el = document.getElementById('sms-banner-otp-code');
  if (el) el.textContent = currentGeneratedOtp;
  return currentGeneratedOtp;
}

function triggerSmsOtpFlow() {
  enteredOtp = '';
  const inp = document.getElementById('otp-hidden-input');
  if (inp) inp.value = '';

  for (let i = 1; i <= 6; i++) {
    const box = document.getElementById(`otp-box-${i}`);
    if (box) {
      box.textContent = '-';
      box.classList.remove('filled');
      if (i === 1) box.classList.add('active-cursor');
      else box.classList.remove('active-cursor');
    }
  }

  const activeOtp = generateRandomOtp();

  const badge = document.getElementById('otp-autofill-badge');
  if (badge) {
    badge.innerHTML = '<i class="fa-solid fa-spinner fa-spin"></i> নতুন এসএমএস ওটিপি অপেক্ষা করা হচ্ছে...';
  }

  const btn = document.getElementById('btn-confirm-otp');
  if (btn) {
    btn.innerHTML = 'OTP নিশ্চিত করুন <i class="fa-solid fa-arrow-right"></i>';
  }

  startOtpTimer();
  clearTimeout(autoFillTimeout);

  autoFillTimeout = setTimeout(() => {
    playSmsTone();
    const banner = document.getElementById('sms-banner');
    if (banner) banner.classList.add('show');

    autoFillTimeout = setTimeout(() => {
      autoFillOtpDigits(activeOtp);
    }, 1200);
  }, 700);
}

function autoFillOtpDigits(code) {
  let index = 0;
  enteredOtp = code;
  const inp = document.getElementById('otp-hidden-input');
  if (inp) inp.value = code;

  const timer = setInterval(() => {
    if (index < code.length) {
      const box = document.getElementById(`otp-box-${index + 1}`);
      if (box) {
        box.textContent = code[index];
        box.classList.add('filled');
        box.classList.remove('active-cursor');
      }
      if (index + 2 <= 6) {
        const nextBox = document.getElementById(`otp-box-${index + 2}`);
        if (nextBox) nextBox.classList.add('active-cursor');
      }
      index++;
    } else {
      clearInterval(timer);
      onOtpFullyEntered();
    }
  }, 150);
}

function onOtpFullyEntered() {
  const badge = document.getElementById('otp-autofill-badge');
  if (badge) {
    badge.innerHTML = `<i class="fa-solid fa-circle-check" style="color: var(--income);"></i> SMS থেকে অটো-রিড হয়েছে: <b>${currentGeneratedOtp}</b>`;
  }
  const btn = document.getElementById('btn-confirm-otp');
  if (btn) {
    btn.innerHTML = '<i class="fa-solid fa-circle-check"></i> OTP কোড নিশ্চিত ✓';
  }
  showToast('✓ ওটিপি সফলভাবে পূরণ ও যাচাই হয়েছে!');
  setTimeout(() => {
    const banner = document.getElementById('sms-banner');
    if (banner) banner.classList.remove('show');
    verifyOtpAndProceed();
  }, 850);
}

function applyAutoFillOtp() {
  clearTimeout(autoFillTimeout);
  autoFillOtpDigits(currentGeneratedOtp);
  const banner = document.getElementById('sms-banner');
  if (banner) banner.classList.remove('show');
}

function resendOtpSms() {
  const newOtp = generateRandomOtp();
  showToast(`নতুন ওটিপি কোড পাঠানো হয়েছে: ${newOtp}`);
  triggerSmsOtpFlow();
}

function verifyOtpAndProceed() {
  if (enteredOtp !== currentGeneratedOtp) {
    showToast(`ভুল OTP কোড! সঠিক কোড: ${currentGeneratedOtp}`);
    return;
  }
  clearInterval(otpCountdownTimer);
  const banner = document.getElementById('sms-banner');
  if (banner) banner.classList.remove('show');
  showToast('OTP সফলভাবে যাচাই হয়েছে!');
  proceedToStep(3);
}

function uploadNidPhoto(side) {
  showToast(`NID ${side === 'front' ? 'সামনের' : 'পেছনের'} ছবি সফলভাবে স্ক্যান ও যাচাই হয়েছে ✓`);
}

function retakeFaceScan() {
  showToast('লাইভ ফেস ডিটেকশন ও চোখের পলক সফলভাবে যাচাই হয়েছে ✓');
}

function finishRegistration() {
  const name = document.getElementById('reg-fullname').value.trim();
  const pin = document.getElementById('reg-pin').value.trim();
  const confirmPin = document.getElementById('reg-pin-confirm').value.trim();
  const occ = document.getElementById('reg-occupation').value;
  const nom = document.getElementById('reg-nominee').value.trim();

  if (pin.length !== 5 || pin !== confirmPin) {
    showToast('উভয় ঘরে ৫-সংখ্যার সঠিক পিন দিন');
    return;
  }

  registeredName = name || 'Ahnaf Hussain';
  registeredPin = pin;
  registeredOccupation = occ;
  registeredNominee = nom;
  isRegistered = true;

  if (fbUnsubUser) { try { fbUnsubUser(); } catch (e) {} fbUnsubUser = null; }
  if (fbUnsubTx) { try { fbUnsubTx(); } catch (e) {} fbUnsubTx = null; }
  if (fbPollInterval) { clearInterval(fbPollInterval); fbPollInterval = null; }
  transactions = [];
  incomingRequests = [];
  localStorage.removeItem('my_cash_requests');

  balance = 25000.00;
  totalIncome = 25000.00;
  totalExpense = 0.00;

  const welcomeTrx = '9W' + Math.random().toString(36).substring(2, 8).toUpperCase();
  transactions = [
    {
      id: 'tx_welcome',
      type: 'add',
      title: 'e-KYC নিবন্ধন স্বাগতম বোনাস',
      trx: welcomeTrx,
      time: 'আজকে',
      amount: 25000.00,
      fee: 0
    }
  ];

  localStorage.setItem('my_cash_registered', 'true');
  localStorage.setItem('my_cash_phone', registeredPhone);
  localStorage.setItem('my_cash_name', registeredName);
  localStorage.setItem('my_cash_pin', registeredPin);
  localStorage.setItem('my_cash_occ', registeredOccupation);
  localStorage.setItem('my_cash_nom', registeredNominee);
  localStorage.setItem('my_cash_balance', balance.toString());
  localStorage.setItem('my_cash_income', totalIncome.toString());
  localStorage.setItem('my_cash_expense', totalExpense.toString());
  localStorage.setItem('my_cash_transactions', JSON.stringify(transactions));
  saveCurrentAccountToVault();

  document.getElementById('user-display-phone').textContent = `+88 ${registeredPhone}`;
  document.getElementById('home-name').textContent = registeredName;
  const hpSubReg = document.getElementById('home-phone-sub');
  if (hpSubReg) hpSubReg.textContent = registeredPhone;
  document.getElementById('home-avatar').textContent = registeredName[0].toUpperCase();
  document.getElementById('prof-name').textContent = registeredName;
  document.getElementById('prof-phone').textContent = `+88 ${registeredPhone}`;
  document.getElementById('prof-avatar').textContent = registeredName[0].toUpperCase();
  document.getElementById('prof-occ').textContent = registeredOccupation;
  document.getElementById('prof-nom').textContent = registeredNominee;
  document.getElementById('qr-user-name').textContent = registeredName;
  document.getElementById('qr-user-phone').textContent = `+88 ${registeredPhone}`;
  document.getElementById('acc-main-phone').textContent = `+88 ${registeredPhone} • সক্রিয়`;

  renderTransactions();
  updateBalanceDisplays();

  if (typeof bindFirebaseLiveSync === 'function') {
    bindFirebaseLiveSync(cleanBdPhone(registeredPhone), true);
  }

  showToast('🎉 NID ও OTP ভেরিফিকেশন সম্পন্ন! এবার পিন দিয়ে লগ ইন করুন।');

  setTimeout(() => {
    document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
    document.getElementById('screen-login').classList.add('active');
    clearPin();
  }, 700);
}

function pressKey(num) {
  if (enteredPin.length < 5) {
    enteredPin += num;
    renderPin();
  }
}

function deletePin() {
  if (enteredPin.length > 0) {
    enteredPin = enteredPin.substring(0, enteredPin.length - 1);
    renderPin();
  }
}

function clearPin() {
  enteredPin = '';
  renderPin();
}

function renderPin() {
  const view = document.getElementById('pin-dots-view');
  const nextBar = document.getElementById('login-next-bar');

  if (enteredPin.length === 0) {
    view.className = 'pin-placeholder';
    view.textContent = 'Enter My Cash PIN';
    nextBar.classList.remove('active');
  } else {
    view.className = 'pin-dots';
    view.textContent = '• '.repeat(enteredPin.length).trim();
    if (enteredPin.length === 5) {
      nextBar.classList.add('active');
    } else {
      nextBar.classList.remove('active');
    }
  }
}

function submitLoginPin() {
  if (!isRegistered) {
    showToast('প্রথমে রেজিস্ট্রেশন সম্পন্ন করা আবশ্যক!');
    document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
    document.getElementById('screen-reg').classList.add('active');
    proceedToStep(1);
    return;
  }

  if (enteredPin !== registeredPin) {
    showToast('ভুল পিন দিয়েছেন! সঠিক পিন দিয়ে চেষ্টা করুন।');
    return;
  }

  showToast('লগ ইন সফল হয়েছে! স্বাগতম।');
  goToHome();
}

function handleLoginBack() {
  if (confirm('আপনি কি পূর্বের স্ক্রিনে যেতে চান অথবা নতুন করে রেজিস্ট্রেশন পরীক্ষা করতে চান?')) {
    resetAppForDemo();
  }
}

function openBiometricSetup() {
  if (!isRegistered) {
    showToast('প্রথমে রেজিস্ট্রেশন সম্পন্ন করুন!');
    return;
  }
  document.getElementById('screen-login').classList.remove('active');
  document.getElementById('screen-biometric').classList.add('active');
}

function backToLogin() {
  document.getElementById('screen-biometric').classList.remove('active');
  document.getElementById('screen-login').classList.add('active');
}

function confirmBiometricLogin() {
  if (!isRegistered || localStorage.getItem('my_cash_registered') !== 'true') {
    showToast('⚠️ রেজিস্ট্রেশন ছাড়া লগ ইন করা যাবে না!');
    return;
  }
  showToast('Touch/Face ID সফলভাবে যাচাই হয়েছে!');
  document.getElementById('screen-biometric').classList.remove('active');
  goToHome();
}

function goToHome() {
  if (!isRegistered || localStorage.getItem('my_cash_registered') !== 'true') {
    showToast('⚠️ রেজিস্ট্রেশন ছাড়া প্রবেশ করা যাবে না!');
    document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
    document.getElementById('screen-reg').classList.add('active');
    proceedToStep(1);
    return;
  }
  document.querySelectorAll('.modal-overlay').forEach(m => m.style.display = 'none');
  document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
  document.getElementById('screen-home').classList.add('active');
  document.getElementById('bottom-nav').style.display = 'flex';
  setNavActive(0);
  renderTransactions();
  renderIncomingRequests();
  updateBalanceDisplays();
  saveCurrentAccountToVault();
  renderSavedAccountsSwitcher();
}

function setNavActive(idx) {
  const items = document.querySelectorAll('.app-nav-item');
  items.forEach((item, i) => {
    if (i === idx) item.classList.add('active');
    else item.classList.remove('active');
  });
}

function logoutToLock() {
  document.getElementById('bottom-nav').style.display = 'none';
  document.querySelectorAll('.modal-overlay').forEach(m => m.style.display = 'none');
  document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
  document.getElementById('screen-login').classList.add('active');
  clearPin();
  showToast('লগ আউট সম্পন্ন হয়েছে');
}

function resetAppForDemo() {

  localStorage.removeItem('my_cash_registered');
  localStorage.removeItem('my_cash_phone');
  localStorage.removeItem('my_cash_name');
  localStorage.removeItem('my_cash_pin');
  localStorage.removeItem('my_cash_occ');
  localStorage.removeItem('my_cash_nom');
  localStorage.removeItem('my_cash_balance');
  localStorage.removeItem('my_cash_income');
  localStorage.removeItem('my_cash_expense');
  localStorage.removeItem('my_cash_transactions');

  if (fbUnsubUser) { try { fbUnsubUser(); } catch (e) {} fbUnsubUser = null; }
  if (fbUnsubTx) { try { fbUnsubTx(); } catch (e) {} fbUnsubTx = null; }
  if (fbPollInterval) { clearInterval(fbPollInterval); fbPollInterval = null; }
  transactions = [];
  incomingRequests = [];
  localStorage.removeItem('my_cash_requests');

  balance = 25000.00;
  totalIncome = 25000.00;
  totalExpense = 0.00;

  isRegistered = false;
  document.querySelectorAll('.modal-overlay').forEach(m => m.style.display = 'none');
  document.getElementById('bottom-nav').style.display = 'none';
  document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
  document.getElementById('screen-reg').classList.add('active');
  proceedToStep(1);
  clearPin();
  showToast('অ্যাকাউন্ট রিসেট হয়েছে! নতুন রেজিস্ট্রেশন ও ওটিপি পরীক্ষা করুন।');
}

function goToRegistrationFlow() {

  const pInp = document.getElementById('reg-phone');
  if (pInp) pInp.value = '';
  const fnInp = document.getElementById('reg-fullname');
  if (fnInp) fnInp.value = '';
  const nidInp = document.getElementById('reg-nid-num');
  if (nidInp) nidInp.value = '';
  const pinInp = document.getElementById('reg-pin');
  if (pinInp) pinInp.value = '';
  const pinConfInp = document.getElementById('reg-pin-confirm');
  if (pinConfInp) pinConfInp.value = '';

  document.querySelectorAll('.modal-overlay').forEach(m => m.style.display = 'none');
  document.getElementById('bottom-nav').style.display = 'none';
  document.querySelectorAll('.screen').forEach(s => s.classList.remove('active'));
  document.getElementById('screen-reg').classList.add('active');
  proceedToStep(1);
  clearPin();
  onPhoneInputChanged();
  showToast('নতুন My Cash অ্যাকাউন্ট নিবন্ধন পেজে স্বাগতম!');
}

function toggleLanguage() {
  isBangla = !isBangla;
  const B = isBangla;

  document.querySelectorAll('.lang-btn-text').forEach(el => el.textContent = B ? 'English' : 'বাংলা');
  _t('lbl-install-txt-login', B ? 'ইনস্টল' : 'Install');
  _t('lbl-install-txt-home', B ? 'ইনস্টল' : 'Install');

  _t('lbl-login-heading', B ? 'লগ ইন' : 'Log In');
  _t('lbl-login-sub', B ? 'আপনার My Cash অ্যাকাউন্টে' : 'to your My Cash account');
  _t('lbl-account', B ? 'অ্যাকাউন্ট নম্বর' : 'Account Number');
  _t('lbl-change-num', B ? 'নতুন নম্বর?' : 'New number?');
  _t('lbl-pin', B ? 'My Cash পিন' : 'My Cash PIN');
  _t('lbl-forgot-pin', B ? 'পিন ভুলে গেছেন? রিসেট করুন' : 'Forgot PIN? Try PIN Reset');
  _t('lbl-reg-title', B ? 'নতুন অ্যাকাউন্ট রেজিস্ট্রেশন' : 'New Account Registration');
  _t('lbl-reg-sub', B ? 'অ্যাকাউন্ট নেই? জাতীয় পরিচয়পত্র দিয়ে খুলুন' : "Don't have an account? Open with NID");
  _t('lbl-reg-action', B ? 'নিবন্ধন' : 'Register');
  _t('lbl-next-bar', B ? 'পরবর্তী' : 'Next');

  const pinView = document.getElementById('pin-dots-view');
  if (pinView && (pinView.textContent === 'Enter My Cash PIN' || pinView.textContent === 'My Cash PIN লিখুন')) {
    pinView.textContent = B ? 'My Cash PIN লিখুন' : 'Enter My Cash PIN';
  }

  _t('lbl-back-to-login', B ? 'লগ ইন-এ ফিরে যান' : 'Back to Login');
  _t('lbl-reg-badge', B ? 'e-KYC নিবন্ধন' : 'e-KYC Registration');
  _t('lbl-reg-s1-title', B ? 'My Cash একাউন্ট নিবন্ধন' : 'My Cash Account Registration');
  _t('lbl-reg-s1-sub', B ? 'বাংলাদেশ ব্যাংক ও বিকাশ গাইডলাইন অনুযায়ী রেজিস্ট্রেশন বাধ্যতামূলক।' : 'Registration is mandatory as per Bangladesh Bank guidelines.');
  _t('lbl-reg-phone', B ? 'মোবাইল নম্বর (SIM Card)' : 'Mobile Number (SIM Card)');
  _t('lbl-reg-op', B ? 'মোবাইল অপারেটর নির্বাচন করুন' : 'Select Mobile Operator');
  _t('lbl-reg-binding', B ? '🛡 আপনার ডিভাইস ও সিম অটো-বাইন্ডিং দ্বারা ১০০% সুরক্ষিত।' : '🛡 Your device & SIM are 100% protected by auto-binding.');
  _t('btn-reg-s1-next', B ? 'OTP পাঠান ও পরবর্তী ধাপ →' : 'Send OTP & Next Step →');
  _t('lbl-reg-existing', B ? 'ইতিমধ্যে একাউন্ট আছে? সরাসরি লগ ইন করুন →' : 'Already have an account? Log In →');
  _t('lbl-reg-s2-title', B ? '৬-সংখ্যার OTP কোড যাচাই' : 'Verify 6-Digit OTP Code');
  _t('lbl-otp-time-prefix', B ? 'সময় বাকি:' : 'Time remaining:');
  _t('lbl-otp-resend', B ? 'পুনরায় কোড পাঠান' : 'Resend Code');
  _t('btn-otp-back', B ? 'পেছনে' : 'Back');
  _t('btn-confirm-otp', B ? 'OTP যাচাই করুন →' : 'Verify OTP →');
  _t('lbl-reg-s3-title', B ? 'স্মার্ট NID কার্ড ভেরিফিকেশন' : 'Smart NID Card Verification');
  _t('lbl-reg-s3-sub', B ? 'আপনার জাতীয় পরিচয়পত্রের তথ্য নিশ্চিত করুন।' : 'Please confirm your National ID card details.');
  _t('lbl-reg-name', B ? 'পূর্ণ নাম (NID অনুযায়ী)' : 'Full Name (as per NID)');
  _t('lbl-reg-nid', B ? 'স্মার্ট NID নম্বর (১০ বা ১৭ সংখ্যা)' : 'Smart NID Number (10 or 17 digits)');
  _t('lbl-reg-dob', B ? 'জন্মতারিখ (দিন/মাস/বছর)' : 'Date of Birth (DD/MM/YYYY)');
  _t('lbl-nid-back', B ? 'NID পেছনের ছবি ✓' : 'NID Back Photo ✓');
  _t('lbl-reg-s4-title', B ? 'চেহারা স্ক্যান ও তথ্যাবলি' : 'Face Scan & Personal Info');
  _t('lbl-reg-s4-sub', B ? 'লাইভ সেলফি ও বাংলাদেশ ব্যাংক নির্দেশিত তথ্য দিন।' : 'Provide live selfie and Bangladesh Bank required information.');
  _t('lbl-face-done', B ? 'ফেস স্ক্যান সম্পন্ন ✓' : 'Face Scan Done ✓');
  _t('lbl-reg-occ', B ? 'পেশা (Occupation)' : 'Occupation');
  _t('lbl-reg-nom', B ? 'নমিনির নাম ও সম্পর্ক' : 'Nominee Name & Relation');
  _t('lbl-reg-s5-title', B ? 'নতুন ৫-সংখ্যার পিন সেট করুন' : 'Set New 5-Digit PIN');
  _t('lbl-reg-s5-sub', B ? 'লগ ইন ও প্রতিটি লেনদেনে আপনার গোপন পিন প্রয়োজন হবে।' : 'Your secret PIN will be required to log in and for every transaction.');
  _t('lbl-pin-new', B ? 'নতুন পিন (৫ সংখ্যা)' : 'New PIN (5 digits)');
  _t('lbl-pin-conf', B ? 'পিন পুনরায় দিন' : 'Confirm PIN');
  _t('lbl-pin-warn', B ? '⚠ আপনার পিন সম্পূর্ণ গোপন রাখুন। কাউকে কখনোই পিন শেয়ার করবেন না।' : '⚠ Keep your PIN completely secret. Never share your PIN with anyone.');
  _t('btn-finish-reg', B ? '✓ সম্পন্ন করুন' : '✓ Complete Registration');

  _t('lbl-bio-header', B ? 'Touch/Face ID' : 'Touch/Face ID');
  _t('lbl-bio-title', B ? 'Touch/Face ID চালু করুন' : 'Enable Touch/Face ID');
  _t('lbl-bio-sub', B ? 'লগ ইন করার জন্য আপনার হ্যান্ডসেটের Touch/Face ID ব্যবহৃত হবে' : 'Your handset Touch/Face ID will be used for login');
  _t('lbl-bio-sec-title', B ? 'তথ্য সুরক্ষিত' : 'Information Secured');
  _t('lbl-bio-sec-body', B ? 'My Cash আপনার হ্যান্ডসেট থেকে Touch/Face ID তথ্য সংরক্ষণ করবে না' : 'My Cash will not store Touch/Face ID information from your handset');
  _t('lbl-bio-own-title', B ? 'শুধুমাত্র আপনার Touch/Face ID দিন' : 'Add Your Touch/Face ID Only');
  _t('lbl-bio-own-body', B ? 'ব্যক্তিগত তথ্য নিরাপদ রাখতে আপনার ফোনে অন্য কারো Touch/Face ID যুক্ত করবেন না' : 'To keep personal information safe, do not add others Touch/Face ID in your handset');
  _t('lbl-bio-next', B ? 'পরবর্তী' : 'Next');

  _t('lbl-home-ekyc', B ? '✓ e-KYC ভেরিফায়েড' : '✓ e-KYC Verified');
  _t('lbl-home-income-title', B ? 'মোট ইনকাম' : 'Total Income');
  _t('lbl-home-expense-title', B ? 'মোট ব্যয়' : 'Total Expense');
  _t('lbl-recent-tx', B ? 'সাম্প্রতিক লেনদেন' : 'Recent Transactions');
  _t('lbl-see-all', B ? 'সব দেখুন' : 'See All');
  if (!isRevealed) {
    _t('tap-balance-lbl', B ? 'ব্যালেন্স জানতে ট্যাপ করুন' : 'Tap to see balance');
  } else {
    _t('tap-balance-lbl', B ? 'ব্যালেন্স লুকান' : 'Hide Balance');
  }

  _t('srv-name-send', B ? 'সেন্ড মানি' : 'Send Money');
  _t('srv-name-cashout', B ? 'ক্যাশ আউট' : 'Cash Out');
  _t('srv-name-voucher', B ? 'ভাউচার / কুপন' : 'Voucher / Coupon');
  _t('srv-name-payment', B ? 'পেমেন্ট' : 'Payment');
  _t('srv-name-add', B ? 'অ্যাড মানি' : 'Add Money');
  _t('srv-name-paybill', B ? 'পে বিল' : 'Pay Bill');
  _t('srv-name-savings', B ? 'সেভিংস' : 'Savings');
  _t('srv-name-split', B ? 'বিল স্প্লিট' : 'Split Bill');
  _t('lbl-home-req-money', B ? 'টাকা রিকোয়েস্ট' : 'Request Money');
  _t('lbl-home-recharge', B ? 'মোবাইল রিচার্জ' : 'Mobile Recharge');

  _t('nav-lbl-home', B ? 'হোম' : 'Home');
  _t('nav-lbl-acc', B ? 'অ্যাকাউন্ট' : 'Accounts');
  _t('nav-lbl-stmt', B ? 'স্টেটমেন্ট' : 'Statement');
  _t('nav-lbl-prof', B ? 'প্রোফাইল' : 'Profile');

  _th('lbl-modal-sm-title', B ? '<i class="fa-solid fa-paper-plane" style="color:var(--primary);"></i> সেন্ড মানি (Send Money)' : '<i class="fa-solid fa-paper-plane" style="color:var(--primary);"></i> Send Money');
  _t('lbl-sm-recip', B ? 'প্রাপকের নম্বর' : 'Recipient Number');
  _t('lbl-sm-amt', B ? 'পরিমাণ (৳)' : 'Amount (৳)');
  _t('lbl-sm-ref', B ? 'রেফারেন্স (ঐচ্ছিক)' : 'Reference (Optional)');
  _t('lbl-sm-pin', B ? '৫-সংখ্যার পিন দিন' : 'Enter 5-Digit PIN');
  _t('lbl-sm-fee-text', B ? 'চার্জ:' : 'Charge:');
  _t('lbl-sm-avail-text', B ? 'ব্যবহারযোগ্য ব্যালেন্স:' : 'Available Balance:');
  _t('lbl-sm-rec-title', B ? 'সেন্ড মানি সফল হয়েছে' : 'Send Money Successful');
  _t('lbl-sm-rec-lbl-recip', B ? 'প্রাপক' : 'Recipient');
  _t('lbl-sm-rec-lbl-trx', B ? 'TrxID' : 'TrxID');
  _t('lbl-sm-rec-lbl-fee', B ? 'চার্জ' : 'Charge');
  _t('lbl-sm-rec-lbl-newbal', B ? 'নতুন ব্যালেন্স' : 'New Balance');
  _t('lbl-sm-rec-lbl-time', B ? 'সময়' : 'Time');
  _th('btn-sm-share', B ? '<i class="fa-solid fa-share-nodes"></i> শেয়ার' : '<i class="fa-solid fa-share-nodes"></i> Share');
  _th('btn-sm-home', B ? 'হোমে ফিরে যান' : 'Back to Home');

  _th('lbl-modal-co-title', B ? '<i class="fa-solid fa-money-bill-wave" style="color:var(--primary);"></i> ক্যাশ আউট (Cash Out)' : '<i class="fa-solid fa-money-bill-wave" style="color:var(--primary);"></i> Cash Out');
  _t('lbl-co-agent', B ? 'এজেন্ট নম্বর বা কিউআর কোড' : 'Agent Number or QR Code');
  _t('lbl-co-amt', B ? 'টাকার পরিমাণ (৳)' : 'Amount (৳)');
  _t('lbl-co-pin', B ? '৫-সংখ্যার পিন' : '5-Digit PIN');
  _t('lbl-co-fee-text', B ? 'ক্যাশ আউট চার্জ (১%):' : 'Cash Out Charge (1%):');
  _t('lbl-co-tot-text', B ? 'মোট কাটা হবে:' : 'Total to Deduct:');
  _t('lbl-co-rec-title', B ? 'ক্যাশ আউট সফল হয়েছে' : 'Cash Out Successful');
  _t('lbl-co-rec-lbl-agent', B ? 'এজেন্ট' : 'Agent');
  _t('lbl-co-rec-lbl-trx', B ? 'TrxID' : 'TrxID');
  _t('lbl-co-rec-lbl-newbal', B ? 'নতুন ব্যালেন্স' : 'New Balance');
  _th('btn-co-share', B ? '<i class="fa-solid fa-share-nodes"></i> শেয়ার' : '<i class="fa-solid fa-share-nodes"></i> Share');
  _th('btn-co-home', B ? 'হোমে ফিরে যান' : 'Back to Home');

  _th('lbl-modal-rc-title', B ? '<i class="fa-solid fa-mobile-screen-button" style="color:var(--primary);"></i> মোবাইল রিচার্জ' : '<i class="fa-solid fa-mobile-screen-button" style="color:var(--primary);"></i> Mobile Recharge');
  _t('lbl-rc-phone', B ? 'মোবাইল নম্বর' : 'Mobile Number');
  _t('lbl-rc-op', B ? 'অপারেটর ও টাইপ' : 'Operator & Type');
  _t('lbl-rc-offers', B ? 'অফার নির্বাচন করুন' : 'Select Offer');
  _t('lbl-rc-amt', B ? 'পরিমাণ (৳)' : 'Amount (৳)');
  _t('btn-rc-submit', B ? 'রিচার্জ করুন →' : 'Recharge Now →');

  _th('lbl-modal-pay-title', B ? '<i class="fa-solid fa-bag-shopping" style="color:var(--primary);"></i> পেমেন্ট' : '<i class="fa-solid fa-bag-shopping" style="color:var(--primary);"></i> Payment');
  _t('lbl-pay-merch', B ? 'মার্চেন্ট নম্বর বা আইডি' : 'Merchant Number or ID');
  _t('lbl-pay-amt', B ? 'পরিমাণ (৳)' : 'Amount (৳)');
  _t('lbl-pay-inv', B ? 'ইনভয়েস / রেফারেন্স' : 'Invoice / Reference');
  _t('btn-pay-submit', B ? 'পেমেন্ট করুন →' : 'Pay Now →');
  _th('btn-pay-scan-qr', B ? '<i class="fa-solid fa-qrcode"></i> বাংলা QR স্ক্যান করে পেমেন্ট করুন' : '<i class="fa-solid fa-qrcode"></i> Scan Bangla QR to Pay');

  _th('lbl-modal-am-title', B ? '<i class="fa-solid fa-credit-card" style="color:var(--primary);"></i> অ্যাড মানি' : '<i class="fa-solid fa-credit-card" style="color:var(--primary);"></i> Add Money');
  _t('lbl-am-src', B ? 'উৎস নির্বাচন করুন' : 'Select Source');
  _t('lbl-am-amt', B ? 'পরিমাণ (৳)' : 'Amount (৳)');
  _t('btn-am-submit', B ? 'অ্যাড মানি করুন →' : 'Add Money →');

  _th('lbl-modal-pb-title', B ? '<i class="fa-solid fa-receipt" style="color:var(--primary);"></i> পে বিল' : '<i class="fa-solid fa-receipt" style="color:var(--primary);"></i> Pay Bill');
  _t('lbl-pb-org', B ? 'প্রতিষ্ঠান নির্বাচন করুন' : 'Select Organization');
  _t('lbl-pb-acc', B ? 'অ্যাকাউন্ট / কাস্টমার নম্বর' : 'Account / Customer Number');
  _t('lbl-pb-amt', B ? 'বিলের পরিমাণ (৳)' : 'Bill Amount (৳)');
  _t('btn-pb-submit', B ? 'বিল পরিশোধ করুন →' : 'Pay Bill →');

  _th('lbl-modal-sav-title', B ? '<i class="fa-solid fa-piggy-bank" style="color:var(--primary);"></i> সেভিংস' : '<i class="fa-solid fa-piggy-bank" style="color:var(--primary);"></i> Savings');
  _t('lbl-sav-text', B ? 'সেভিংস একাউন্ট খুলুন এবং মুনাফা অর্জন করুন।' : 'Open a savings account and earn profit.');
  _t('lbl-sav-fi', B ? 'আর্থিক প্রতিষ্ঠান নির্বাচন' : 'Select Financial Institution');
  _t('lbl-sav-tenure', B ? 'মেয়াদ নির্বাচন করুন' : 'Select Tenure');
  _t('btn-sav-submit', B ? 'সেভিংস চালু করুন →' : 'Open Savings →');

  _th('lbl-modal-bud-title', B ? '<i class="fa-solid fa-chart-pie" style="color:var(--primary);"></i> মাসিক বাজেট' : '<i class="fa-solid fa-chart-pie" style="color:var(--primary);"></i> Monthly Budget');
  _t('lbl-bud-food', B ? 'খাদ্য ও মুদিখানা (৳)' : 'Food & Groceries (৳)');
  _t('lbl-bud-commute', B ? 'যাতায়াত ও পরিবহন (৳)' : 'Commute & Transport (৳)');
  _t('lbl-bud-util', B ? 'ইউটিলিটি ও বিল (৳)' : 'Utilities & Bills (৳)');
  _t('btn-bud-submit', B ? 'বাজেট সেভ করুন →' : 'Save Budget →');

  _th('lbl-modal-acc-title', B ? '<i class="fa-solid fa-wallet" style="color:var(--primary);"></i> অ্যাকাউন্ট সমূহ' : '<i class="fa-solid fa-wallet" style="color:var(--primary);"></i> Accounts');
  _t('lbl-acc-primary-desc', B ? 'আপনার প্রাথমিক My Cash মোবাইল ব্যাংকিং একাউন্ট' : 'Your primary My Cash mobile banking account');
  _t('lbl-acc-banks-head', B ? 'সংযুক্ত ব্যাংক একাউন্ট' : 'Linked Bank Accounts');
  _t('lbl-acc-cards-head', B ? 'সংযুক্ত কার্ড' : 'Linked Cards');
  _t('btn-acc-add', B ? '+ নতুন একাউন্ট / কার্ড যুক্ত করুন' : '+ Add New Account / Card');

  _th('lbl-modal-stmt-title', B ? '<i class="fa-solid fa-receipt" style="color:var(--primary);"></i> লেনদেন বিবরণী' : '<i class="fa-solid fa-receipt" style="color:var(--primary);"></i> Transaction Statement');
  _t('filter-all', B ? 'সব' : 'All');
  _t('filter-send', B ? 'সেন্ড' : 'Send');
  _t('filter-cashout', B ? 'ক্যাশ আউট' : 'Cash Out');
  _t('filter-recharge', B ? 'রিচার্জ' : 'Recharge');
  _t('filter-payment', B ? 'পেমেন্ট' : 'Payment');
  _t('btn-stmt-pdf', B ? '↓ PDF ডাউনলোড করুন' : '↓ Download PDF');

  _th('lbl-modal-lim-title', B ? '<i class="fa-solid fa-chart-simple" style="color:var(--primary);"></i> দৈনিক লিমিট ও চার্জ' : '<i class="fa-solid fa-chart-simple" style="color:var(--primary);"></i> Daily Limits & Charges');
  _t('th-lim-service', B ? 'সেবা' : 'Service');
  _t('th-lim-daily', B ? 'দৈনিক সীমা' : 'Daily Limit');
  _t('th-lim-fee', B ? 'চার্জ' : 'Charge');
  _t('td-lim-sm', B ? 'সেন্ড মানি' : 'Send Money');
  _t('td-lim-sm-fee', B ? '৳ ০.০০ (৫টি প্রিয়)' : '৳ 0.00 (5 Favorites)');
  _t('td-lim-co', B ? 'ক্যাশ আউট' : 'Cash Out');
  _t('td-lim-rc', B ? 'মোবাইল রিচার্জ' : 'Mobile Recharge');
  _t('td-lim-rc-fee', B ? 'ফ্রি' : 'Free');
  _t('td-lim-pay', B ? 'পেমেন্ট' : 'Payment');
  _t('td-lim-pay-fee', B ? 'ফ্রি' : 'Free');
  _t('td-lim-am', B ? 'অ্যাড মানি' : 'Add Money');
  _t('td-lim-am-fee', B ? 'ফ্রি' : 'Free');
  _t('btn-lim-ok', B ? 'ঠিক আছে' : 'OK');

  _th('lbl-modal-qr-title', B ? '<i class="fa-solid fa-qrcode" style="color:var(--primary);"></i> বাংলা QR (Bangla QR)' : '<i class="fa-solid fa-qrcode" style="color:var(--primary);"></i> Bangla QR');
  _t('btn-tab-myqr', B ? 'আমার বাংলা QR' : 'My Bangla QR');
  _t('btn-tab-scan', B ? 'QR স্ক্যান করুন' : 'Scan Bangla QR');
  _t('lbl-qr-receive-desc', B ? 'টাকা গ্রহণ করতে যেকোনো ব্যাংক বা MFS অ্যাপ দিয়ে এই বাংলা QR স্ক্যান করুন' : 'Scan this interoperable Bangla QR from any bank or MFS app to pay');
  _t('lbl-qr-scan-desc', B ? 'মার্চেন্ট বা এজেন্টের বাংলা QR কোড ফ্রেমের ভেতরে রাখুন' : 'Place merchant or agent Bangla QR code inside the frame');

  _th('lbl-modal-prof-title', B ? '<i class="fa-solid fa-user-shield" style="color:var(--primary);"></i> মাই ক্যাশ প্রোফাইল' : '<i class="fa-solid fa-user-shield" style="color:var(--primary);"></i> My Cash Profile');
  _t('lbl-prof-verified', B ? '✓ জাতীয় পরিচয়পত্র (e-KYC) যাচাইকৃত' : '✓ National ID (e-KYC) Verified');
  _t('lbl-prof-occ-lbl', B ? 'পেশা:' : 'Occupation:');
  _t('lbl-prof-nom-lbl', B ? 'নমিনী:' : 'Nominee:');
  _t('lbl-prof-date-lbl', B ? 'নিবন্ধন তারিখ:' : 'Registration Date:');
  _t('lbl-prof-theme-lbl', B ? 'থিম মোড:' : 'Theme Mode:');
  _th('btn-prof-reset', B ? '<i class="fa-solid fa-rotate-left"></i> অ্যাপ রিসেট করুন' : '<i class="fa-solid fa-rotate-left"></i> Reset App');
  _th('btn-prof-logout', B ? '<i class="fa-solid fa-arrow-right-from-bracket"></i> লগ আউট' : '<i class="fa-solid fa-arrow-right-from-bracket"></i> Log Out');
}

function _t(id, text) {
  const el = document.getElementById(id);
  if (el) el.textContent = text;
}

function _th(id, html) {
  const el = document.getElementById(id);
  if (el) el.innerHTML = html;
}

function updateBalanceDisplays() {
  document.getElementById('acc-main-balance').textContent = `৳ ${balance.toLocaleString('en-US', {minimumFractionDigits: 2})}`;
  document.getElementById('home-income').textContent = `৳ ${totalIncome.toLocaleString('en-US')}`;
  document.getElementById('home-expense').textContent = `৳ ${totalExpense.toLocaleString('en-US')}`;
  if (isRevealed) {
    document.getElementById('val-balance').textContent = `৳ ${balance.toLocaleString('en-US', {minimumFractionDigits: 2})}`;
  }

  localStorage.setItem('my_cash_balance', balance.toString());
  localStorage.setItem('my_cash_income', totalIncome.toString());
  localStorage.setItem('my_cash_expense', totalExpense.toString());
  localStorage.setItem('my_cash_transactions', JSON.stringify(transactions));
  saveCurrentAccountToVault();
}

function toggleBalance() {
  isRevealed = !isRevealed;
  const el = document.getElementById('val-balance');
  const lbl = document.getElementById('tap-balance-lbl');

  if (isRevealed) {
    el.textContent = `৳ ${balance.toLocaleString('en-US', {minimumFractionDigits: 2, maximumFractionDigits: 2})}`;
    lbl.textContent = isBangla ? 'ব্যালেন্স লুকান' : 'Hide Balance';
    clearTimeout(balanceTimer);
    balanceTimer = setTimeout(() => {
      isRevealed = false;
      el.textContent = '৳ ••••••••';
      lbl.textContent = isBangla ? 'ব্যালেন্স জানতে ট্যাপ করুন' : 'Tap to see balance';
    }, 3500);
  } else {
    el.textContent = '৳ ••••••••';
    lbl.textContent = isBangla ? 'ব্যালেন্স জানতে ট্যাপ করুন' : 'Tap to see balance';
    clearTimeout(balanceTimer);
  }
}

function openModal(id) {
  if (!isRegistered) {
    showToast('রেজিস্ট্রেশন ছাড়া কোনো সেবা ব্যবহার করা যাবে না!');
    return;
  }
  const m = document.getElementById(id);
  if (m) m.style.display = 'flex';

  if (id === 'modal-send-money') {
    document.getElementById('sm-avail-balance').textContent = `৳ ${balance.toLocaleString('en-US', {minimumFractionDigits: 2})}`;
    document.getElementById('sm-step-form').style.display = 'block';
    document.getElementById('sm-step-receipt').style.display = 'none';
    document.getElementById('sm-pin').value = '';
    updateSmFee();
    cancelHold('sm');
  } else if (id === 'modal-cash-out') {
    document.getElementById('co-step-form').style.display = 'block';
    document.getElementById('co-step-receipt').style.display = 'none';
    document.getElementById('co-pin').value = '';
    updateCoFee();
    cancelHold('co');
  } else if (id === 'modal-payment') {
    document.getElementById('pay-pin').value = '';
  } else if (id === 'modal-recharge') {
    document.getElementById('rc-pin').value = '';
    const rcPhoneEl = document.getElementById('rc-phone');
    if (rcPhoneEl && !rcPhoneEl.value && registeredPhone) {
      rcPhoneEl.value = cleanBdPhone(registeredPhone);
      onRechargePhoneInput();
    }
  } else if (id === 'modal-statement') {
    renderStatement('all');
  } else if (id === 'modal-accounts') {
    updateBalanceDisplays();
  } else if (id === 'modal-split-bill') {
    renderSplitFriendsUI();
    calculateSplitBill();
  } else if (id === 'modal-profile') {
    saveCurrentAccountToVault();
    renderSavedAccountsSwitcher();
  }
}

function closeModal(id) {
  if (id === 'modal-qr') stopBanglaQrCamera();
  const m = document.getElementById(id);
  if (m) m.style.display = 'none';
  setNavActive(0);
}

function linkNewAccountPrompt() {
  showToast('নতুন ব্যাংক বা কার্ড যুক্ত করার ভেরিফিকেশন পাঠানো হয়েছে ✓');
  closeModal('modal-accounts');
}

function validateHoldAction(type) {
  const pinEl = document.getElementById(`${type}-pin`);
  const pin = pinEl ? pinEl.value.trim() : '';
  if (pin !== registeredPin) {
    showToast('ভুল পিন দিয়েছেন! রেজিস্ট্রেশনের সময় সেট করা ৫-সংখ্যার পিন লিখুন।');
    return false;
  }
  if (type === 'sm') {
    const amount = parseFloat(document.getElementById('sm-amount').value) || 0;
    const recipient = document.getElementById('sm-recipient').value.trim();
    const fee = (recipient.includes('01911') || recipient.includes('সাকিব')) ? 0 : (amount > 500 ? 5 : 0);
    const total = amount + fee;
    const cleanRec = cleanBdPhone(recipient);
    const cleanMe = cleanBdPhone(registeredPhone);
    if (!isValidBdPhone(recipient)) {
      showToast('সঠিক ১১-সংখ্যার প্রাপকের নম্বর দিন (01XXXXXXXXX)!');
      return false;
    }
    if (cleanRec === cleanMe) {
      showToast('নিজের নম্বরে সেন্ড মানি করা যাবে না!');
      return false;
    }
    if (amount <= 0 || total > balance) {
      showToast('অপর্যাপ্ত ব্যালেন্স বা সঠিক পরিমাণ দিন!');
      return false;
    }
  } else if (type === 'co') {
    const agentRaw = document.getElementById('co-agent') ? document.getElementById('co-agent').value.trim() : '';
    if (!isValidBdPhone(agentRaw)) {
      showToast('সঠিক ১১-সংখ্যার এজেন্ট নম্বর দিন (01XXXXXXXXX)!');
      return false;
    }
    const amount = parseFloat(document.getElementById('co-amount').value) || 0;
    const total = amount + (amount * 0.01);
    if (amount <= 0 || total > balance) {
      showToast('অপর্যাপ্ত ব্যালেন্স বা সঠিক পরিমাণ দিন!');
      return false;
    }
  }
  return true;
}

function confirmHoldDirect(type) {
  if (!validateHoldAction(type)) return;
  cancelHold(type);
  triggerAction(type);
}

function startHold(type, ev) {
  if (ev && ev.cancelable) ev.preventDefault();
  if (!validateHoldAction(type)) return;

  holdProgress = 0;
  const progEl = document.getElementById(`${type}-progress`);
  const textEl = document.getElementById(`${type}-hold-text`);
  if (textEl) textEl.classList.add('filling');

  clearInterval(holdTimer);
  holdTimer = setInterval(() => {
    holdProgress += 8;
    if (progEl) progEl.style.width = `${Math.min(100, holdProgress)}%`;
    if (holdProgress >= 100) {
      clearInterval(holdTimer);
      holdTimer = null;
      triggerAction(type);
    }
  }, 40);
}

function cancelHold(type, showHint = false) {
  const wasFilling = holdTimer !== null && holdProgress > 0 && holdProgress < 100;
  clearInterval(holdTimer);
  holdTimer = null;
  holdProgress = 0;
  const progEl = document.getElementById(`${type}-progress`);
  const textEl = document.getElementById(`${type}-hold-text`);
  if (progEl) progEl.style.width = '0%';
  if (textEl) textEl.classList.remove('filling');
  if (showHint && wasFilling) {
    showToast('নিশ্চিত করতে ধরে রাখুন অথবা নিচের সরাসরি বাটনে চাপুন');
  }
}

function triggerAction(type) {
  if (type === 'sm') {
    const amount = parseFloat(document.getElementById('sm-amount').value) || 0;
    const recipient = document.getElementById('sm-recipient').value.trim();
    const fee = (recipient.includes('01911') || recipient.includes('সাকিব')) ? 0 : (amount > 500 ? 5 : 0);
    const total = amount + fee;

    const cleanRec = cleanBdPhone(recipient);
    const cleanMe = cleanBdPhone(registeredPhone);
    if (!isValidBdPhone(recipient)) {
      showToast('সঠিক ১১-সংখ্যার প্রাপকের নম্বর দিন (01XXXXXXXXX)!');
      cancelHold('sm');
      return;
    }
    if (cleanRec === cleanMe) {
      showToast('নিজের নম্বরে সেন্ড মানি করা যাবে না!');
      cancelHold('sm');
      return;
    }

    if (amount <= 0 || total > balance) {
      showToast('অপর্যাপ্ত ব্যালেন্স!');
      cancelHold('sm');
      return;
    }

    lastLocalTxAt = Date.now();
    balance -= total;
    totalExpense += total;
    const trx = '9K' + Math.random().toString(36).substring(2, 8).toUpperCase();
    const now = new Date();
    const timeStr = `${now.getHours()}:${now.getMinutes() < 10 ? '0' + now.getMinutes() : now.getMinutes()} PM`;

    document.getElementById('sm-rec-amount').textContent = `৳ ${amount.toLocaleString('en-US', {minimumFractionDigits: 2})}`;
    document.getElementById('sm-rec-phone').textContent = recipient;
    document.getElementById('sm-rec-trx').textContent = trx;
    document.getElementById('sm-rec-fee').textContent = fee === 0 ? '৳ ০.০০' : `৳ ${fee.toFixed(2)}`;
    document.getElementById('sm-rec-new-bal').textContent = `৳ ${balance.toLocaleString('en-US', {minimumFractionDigits: 2})}`;
    document.getElementById('sm-rec-time').textContent = `আজকে, ${timeStr}`;

    transactions.unshift({
      id: 'tx_' + Date.now(),
      type: 'send',
      title: `Send Money to ${recipient}`,
      trx: trx,
      time: 'আজকে, ' + timeStr,
      amount: -total,
      fee: fee
    });

    document.getElementById('sm-step-form').style.display = 'none';
    document.getElementById('sm-step-receipt').style.display = 'block';
    renderTransactions();
    updateBalanceDisplays();
    localStorage.setItem('my_cash_balance', balance.toString());
    localStorage.setItem('my_cash_income', totalIncome.toString());
    localStorage.setItem('my_cash_expense', totalExpense.toString());
    localStorage.setItem('my_cash_transactions', JSON.stringify(transactions));
    showToast('সেন্ড মানি সফল হয়েছে!');

    broadcastTransactionToCloud(registeredPhone, recipient, amount, trx, document.getElementById('sm-ref').value);
  } else if (type === 'co') {
    const agentRaw = document.getElementById('co-agent') ? document.getElementById('co-agent').value.trim() : '';
    if (!isValidBdPhone(agentRaw)) {
      showToast('সঠিক ১১-সংখ্যার এজেন্ট নম্বর দিন (01XXXXXXXXX)!');
      cancelHold('co');
      return;
    }
    const cleanAgent = cleanBdPhone(agentRaw);
    const amount = parseFloat(document.getElementById('co-amount').value) || 0;
    const fee = (amount * 0.01);
    const total = amount + fee;

    if (amount <= 0 || total > balance) {
      showToast('অপর্যাপ্ত ব্যালেন্স!');
      cancelHold('co');
      return;
    }

    lastLocalTxAt = Date.now();
    balance -= total;
    totalExpense += total;
    const trx = '9M' + Math.random().toString(36).substring(2, 8).toUpperCase();
    const now = new Date();
    const timeStr = `${now.getHours()}:${now.getMinutes() < 10 ? '0' + now.getMinutes() : now.getMinutes()} PM`;

    document.getElementById('co-rec-amount').textContent = `৳ ${amount.toLocaleString('en-US', {minimumFractionDigits: 2})}`;
    document.getElementById('co-rec-trx').textContent = trx;
    document.getElementById('co-rec-new-bal').textContent = `৳ ${balance.toLocaleString('en-US', {minimumFractionDigits: 2})}`;

    transactions.unshift({
      id: 'tx_' + Date.now(),
      type: 'cashout',
      title: `ক্যাশ আউট (${cleanAgent})`,
      trx: trx,
      time: 'আজকে, ' + timeStr,
      amount: -total,
      fee: fee
    });

    document.getElementById('co-step-form').style.display = 'none';
    document.getElementById('co-step-receipt').style.display = 'block';
    renderTransactions();
    updateBalanceDisplays();
    saveTransactionToFirebase({
      type: 'cashout',
      title: `Cash Out (${cleanAgent})`,
      trx: trx,
      amount: total,
      fee: fee,
      isIncome: false
    });
    showToast('ক্যাশ আউট সফল হয়েছে ও ডাটাবেসে সেভ হয়েছে!');
  }
}

function setSmAmount(val) {
  document.getElementById('sm-amount').value = val;
  updateSmFee();
}

function updateSmFee() {
  const amount = parseFloat(document.getElementById('sm-amount').value) || 0;
  const recipient = document.getElementById('sm-recipient').value.trim();
  const feeEl = document.getElementById('sm-fee-lbl');
  const isPriyo = (recipient.includes('01911') || recipient.includes('সাকিব'));
  const fee = isPriyo ? 0 : (amount > 500 ? 5 : 0);

  if (feeEl) {
    if (fee === 0) {
      feeEl.innerHTML = '<span style="color: var(--income); font-weight: 800;">৳ ০.০০ (ফ্রি)</span>';
    } else {
      feeEl.innerHTML = '<span style="font-weight: 800;">৳ ৫.০০</span>';
    }
  }
}

function setCoAmount(val) {
  document.getElementById('co-amount').value = val;
  updateCoFee();
}

function updateCoFee() {
  const val = parseFloat(document.getElementById('co-amount').value) || 0;
  const fee = val * 0.01;
  const total = val + fee;
  document.getElementById('co-fee-lbl').textContent = `৳ ${fee.toFixed(2)}`;
  document.getElementById('co-total-lbl').textContent = `৳ ${total.toFixed(2)}`;
}

let currentVoucherCode = 'CASH-SAVE250';
let currentVoucherDiscount = 250;

function switchVoucherTab(tab) {
  const genDiv = document.getElementById('voucher-tab-generate');
  const scanDiv = document.getElementById('voucher-tab-scan');
  const genBtn = document.getElementById('tab-btn-gen-voucher');
  const scanBtn = document.getElementById('tab-btn-scan-voucher');

  if (tab === 'generate') {
    genDiv.style.display = 'block';
    scanDiv.style.display = 'none';
    genBtn.style.background = 'var(--primary)';
    genBtn.style.color = 'white';
    scanBtn.style.background = 'transparent';
    scanBtn.style.color = 'var(--text-secondary)';
  } else {
    genDiv.style.display = 'none';
    scanDiv.style.display = 'block';
    scanBtn.style.background = 'var(--primary)';
    scanBtn.style.color = 'white';
    genBtn.style.background = 'transparent';
    genBtn.style.color = 'var(--text-secondary)';
  }
}

function onVoucherCategoryChange() {
  const cat = document.getElementById('voucher-category').value;
  const amt = parseFloat(document.getElementById('voucher-amount').value) || 250;
  generateNewVoucher();
}

function generateNewVoucher() {
  const amt = parseFloat(document.getElementById('voucher-amount').value) || 250;
  const cat = document.getElementById('voucher-category').value;
  const validity = document.getElementById('voucher-validity').value;
  const randStr = Math.random().toString(36).substring(2, 6).toUpperCase();
  currentVoucherCode = 'CASH-' + randStr + amt;
  currentVoucherDiscount = amt;

  document.getElementById('vc-card-code').textContent = currentVoucherCode;
  document.getElementById('vc-card-val').textContent = `মূল্যমান: ৳ ${amt.toFixed(2)} • মেয়াদ: ${validity}`;
  document.getElementById('manual-coupon-input').value = currentVoucherCode;

  showToast(`🎉 নতুন কুপন তৈরি হয়েছে: ${currentVoucherCode}`);
}

function redeemCoupon() {
  const code = document.getElementById('manual-coupon-input').value.trim().toUpperCase();
  if (!code) {
    showToast('অনুগ্রহ করে কুপন কোড লিখুন');
    return;
  }

  const bonus = currentVoucherDiscount > 0 ? currentVoucherDiscount : 250;
  balance += bonus;
  totalIncome += bonus;
  const trx = '9V' + Math.random().toString(36).substring(2, 8).toUpperCase();

  transactions.unshift({
    id: 'tx_' + Date.now(),
    type: 'add',
    title: `কুপন রিডিম ক্যাশব্যাক (${code})`,
    trx: trx,
    time: 'আজকে',
    amount: bonus,
    fee: 0
  });

  renderTransactions();
  updateBalanceDisplays();
  saveTransactionToFirebase({
    type: 'voucher',
    title: `Voucher Cashback (${code})`,
    trx: trx,
    amount: bonus,
    fee: 0,
    isIncome: true
  });
  closeModal('modal-voucher');
  showToast(`🎉 কুপন ${code} সফলভাবে রিডিম হয়েছে! ৳ ${bonus} ব্যালেন্সে যোগ হয়েছে।`);
}

function simulateScanVoucher() {
  showToast('📷 ক্যামেরা দ্বারা ভাউচার কিউআর কোড স্ক্যান হচ্ছে...');
  setTimeout(() => {
    redeemCoupon();
  }, 900);
}

let currentPaymentMode = 'merchant';

function switchPaymentMode(mode) {
  currentPaymentMode = mode;
  const merchSection = document.getElementById('pay-section-merchant');
  const custSection = document.getElementById('pay-section-customer');
  const merchBtn = document.getElementById('pay-mode-merchant-btn');
  const custBtn = document.getElementById('pay-mode-customer-btn');

  if (mode === 'merchant') {
    merchSection.style.display = 'block';
    custSection.style.display = 'none';
    merchBtn.style.background = 'var(--primary)';
    merchBtn.style.color = 'white';
    custBtn.style.background = 'transparent';
    custBtn.style.color = 'var(--text-secondary)';
  } else {
    merchSection.style.display = 'none';
    custSection.style.display = 'block';
    custBtn.style.background = 'var(--primary)';
    custBtn.style.color = 'white';
    merchBtn.style.background = 'transparent';
    merchBtn.style.color = 'var(--text-secondary)';
  }
}

function submitPayment() {
  const amount = parseFloat(document.getElementById('pay-amount').value) || 0;
  const pin = document.getElementById('pay-pin').value.trim();

  if (currentPaymentMode === 'customer') {
    const custPhoneRaw = document.getElementById('pay-customer-phone').value;
    if (!isValidBdPhone(custPhoneRaw)) {
      showToast('সঠিক ১১-সংখ্যার কাস্টমার নম্বর দিন (01XXXXXXXXX)!');
      return;
    }
  }

  if (amount <= 0 || amount > balance) {
    showToast('অপর্যাপ্ত ব্যালেন্স বা সঠিক পরিমাণ দিন!');
    return;
  }
  if (pin.length !== 5 || pin !== registeredPin) {
    showToast('ভুল পিন! রেজিস্ট্রেশনের সময় সেট করা ৫-সংখ্যার পিন দিন');
    return;
  }

  balance -= amount;
  totalExpense += amount;
  const trx = '9P' + Math.random().toString(36).substring(2, 8).toUpperCase();

  let title = '';
  if (currentPaymentMode === 'merchant') {
    const merch = document.getElementById('pay-merchant').value;
    const inv = document.getElementById('pay-inv').value;
    title = `মার্চেন্ট পেমেন্ট (${merch}) [${inv}]`;
  } else {
    const custPhone = document.getElementById('pay-customer-phone').value;
    const note = document.getElementById('pay-customer-note').value;
    title = `কাস্টমার পেমেন্ট (${custPhone}) - ${note}`;
  }

  transactions.unshift({
    id: 'tx_' + Date.now(),
    type: 'payment',
    title: title,
    trx: trx,
    time: 'আজকে',
    amount: -amount,
    fee: 0
  });

  renderTransactions();
  updateBalanceDisplays();
  const englishPayTitle = currentPaymentMode === 'merchant'
    ? `Merchant Payment (${document.getElementById('pay-merchant').value})`
    : `Customer Payment to ${document.getElementById('pay-customer-phone').value}`;

  saveTransactionToFirebase({
    type: 'payment',
    title: englishPayTitle,
    trx: trx,
    amount: amount,
    fee: 0,
    isIncome: false
  });
  if (currentPaymentMode === 'customer') {
    const custPhone = document.getElementById('pay-customer-phone').value;
    const note = document.getElementById('pay-customer-note').value;
    broadcastTransactionToCloud(registeredPhone, custPhone, amount, trx, `কাস্টমার পেমেন্ট: ${note}`);
  }
  closeModal('modal-payment');
  showToast(`🎉 পেমেন্ট সফল হয়েছে! TrxID: ${trx}`);
}

const billerDirectory = {
  electricity: [
    { name: 'DESCO বিদ্যুৎ (পোস্টপেইড)', bill: 1420.00 },
    { name: 'DESCO স্মার্ট প্রিপেইড মিটার', bill: 850.00 },
    { name: 'DPDC বিদ্যুৎ বিল (ঢাকা)', bill: 1750.00 },
    { name: 'NESCO বিদ্যুৎ বিল (উত্তরাঞ্চল)', bill: 1200.00 },
    { name: 'BREB পল্লিবিদ্যুৎ সমিতি', bill: 980.00 }
  ],
  water: [
    { name: 'ঢাকা ওয়াসা (Dhaka WASA Water)', bill: 650.00 },
    { name: 'চট্টগ্রাম ওয়াসা (CWASA)', bill: 520.00 },
    { name: 'রাজশাহী ওয়াসা (RWASA)', bill: 400.00 }
  ],
  gas: [
    { name: 'তিতাস গ্যাস নন-মিটার (Titas 2-Burner)', bill: 1080.00 },
    { name: 'তিতাস প্রিপেইড মিটার গ্যাস', bill: 750.00 },
    { name: 'কর্ণফুলী গ্যাস (KGDCL)', bill: 975.00 },
    { name: 'জালালাবাদ গ্যাস (JGTDSL)', bill: 890.00 }
  ],
  internet: [
    { name: 'Link3 Technologies ব্রডব্যান্ড', bill: 1050.00 },
    { name: 'Carnival Internet 50Mbps', bill: 1200.00 },
    { name: 'AmberIT ফাইবার অপটিক', bill: 1500.00 },
    { name: 'Dot Internet ব্রডব্যান্ড', bill: 800.00 }
  ]
};

function selectBillCategory(cat) {
  ['elec', 'water', 'gas', 'net'].forEach(k => {
    const el = document.getElementById('bcat-' + k);
    if (el) {
      el.style.border = '1px solid var(--card-border)';
      el.style.background = 'var(--surface)';
    }
  });

  const activeEl = cat === 'electricity' ? 'bcat-elec' :
                   cat === 'water' ? 'bcat-water' :
                   cat === 'gas' ? 'bcat-gas' : 'bcat-net';
  const el = document.getElementById(activeEl);
  if (el) {
    el.style.border = '1.5px solid var(--primary)';
    el.style.background = 'var(--primary-surface)';
  }

  const select = document.getElementById('pb-org');
  select.innerHTML = '';
  const list = billerDirectory[cat] || billerDirectory.electricity;
  list.forEach(b => {
    const opt = document.createElement('option');
    opt.value = b.name;
    opt.textContent = b.name;
    select.appendChild(opt);
  });

  onBillerSelected();
}

function onBillerSelected() {
  const selectedOrg = document.getElementById('pb-org').value;
  let matchedBill = 1420.00;
  for (const cat in billerDirectory) {
    const found = billerDirectory[cat].find(b => b.name === selectedOrg);
    if (found) { matchedBill = found.bill; break; }
  }
  document.getElementById('bill-due-amount').textContent = `৳ ${matchedBill.toFixed(2)}`;
  document.getElementById('pb-amount').value = matchedBill;
}

function checkLiveBill() {
  const acc = document.getElementById('pb-acc').value.trim();
  const org = document.getElementById('pb-org').value;
  if (!acc) {
    showToast('গ্রাহক নম্বর লিখুন');
    return;
  }
  showToast(`🔍 ${org} সার্ভার থেকে বকেয়া অনুসন্ধান সম্পন্ন হয়েছে!`);
  onBillerSelected();
}

function submitAddMoney() {
  const amount = parseFloat(document.getElementById('am-amount').value) || 0;
  const src = document.getElementById('am-source').value;
  if (amount <= 0) return;

  balance += amount;
  totalIncome += amount;
  const trx = '9A' + Math.random().toString(36).substring(2, 8).toUpperCase();
  transactions.unshift({
    id: 'tx_' + Date.now(),
    type: 'add',
    title: `অ্যাড মানি (${src})`,
    trx: trx,
    time: 'আজকে',
    amount: amount,
    fee: 0
  });
  renderTransactions();
  updateBalanceDisplays();
  saveTransactionToFirebase({
    type: 'add',
    title: `Add Money (${src})`,
    trx: trx,
    amount: amount,
    fee: 0,
    isIncome: true
  });
  closeModal('modal-add-money');
  showToast(`৳ ${amount} অ্যাড মানি (ক্যাশ ইন) সফল হয়েছে ও ডাটাবেসে সেভ হয়েছে!`);
}

function submitPayBill() {
  const amount = parseFloat(document.getElementById('pb-amount').value) || 0;
  const org = document.getElementById('pb-org').value;
  if (amount <= 0 || amount > balance) {
    showToast('অপর্যাপ্ত ব্যালেন্স!');
    return;
  }

  balance -= amount;
  totalExpense += amount;
  const trx = '9B' + Math.random().toString(36).substring(2, 8).toUpperCase();
  transactions.unshift({
    id: 'tx_' + Date.now(),
    type: 'payment',
    title: `পে বিল (${org})`,
    trx: trx,
    time: 'আজকে',
    amount: -amount,
    fee: 0
  });
  renderTransactions();
  updateBalanceDisplays();
  saveTransactionToFirebase({
    type: 'paybill',
    title: `Utility Bill Payment (${org})`,
    trx: trx,
    amount: amount,
    fee: 0,
    isIncome: false
  });
  closeModal('modal-pay-bill');
  showToast(`${org} বিল সফলভাবে পরিশোধিত হয়েছে ও ডাটাবেসে সেভ হয়েছে!`);
}

let firebaseDb = null;

let fbConfig = {
  apiKey: "AIzaSyBsF0toRKhHV-58z5ASXv9lGlu5xAq9l5A",
  authDomain: "my-cash-app-2d00f.firebaseapp.com",
  projectId: "my-cash-app-2d00f",
  storageBucket: "my-cash-app-2d00f.firebasestorage.app",
  messagingSenderId: "152234414239",
  appId: "1:152234414239:web:f4257a2705b5b0511512aa",
  measurementId: "G-2MEWB9J9MR"
};

function initFirebase() {
  try {
    if (typeof firebase !== 'undefined') {
      if (!firebase.apps.length) {
        firebase.initializeApp(fbConfig);
      }
      firebaseDb = firebase.firestore();
      console.log('Firebase Cloud Firestore successfully initialized!');

      if (isRegistered && registeredPhone) {
        bindFirebaseLiveSync(cleanBdPhone(registeredPhone));
      }

      document.addEventListener('visibilitychange', () => {
        if (!document.hidden && isRegistered && registeredPhone && firebaseDb) {
          const p = cleanBdPhone(registeredPhone);
          firebaseDb.collection('users').doc(p).get().then(doc => {
            if (doc.exists && typeof doc.data().balance === 'number') {
              const safeBal = Math.max(0, doc.data().balance);
              if (safeBal !== balance) {
                balance = safeBal;
                if (typeof doc.data().totalIncome === 'number') totalIncome = doc.data().totalIncome;
                if (typeof doc.data().totalExpense === 'number') totalExpense = doc.data().totalExpense;
                updateBalanceDisplays();
              }
            }
          }).catch(() => {});
        }
      });
    }
  } catch (err) {
    console.warn('Firebase init fallback to local/cloud sync:', err.message);
  }
}

let fbUnsubUser = null;
let fbUnsubTx = null;
let fbPollInterval = null;
let lastLocalTxAt = 0;

let incomingRequests = [];
try {
  incomingRequests = JSON.parse(localStorage.getItem('my_cash_requests') || '[]');
} catch (e) {}

function syncLocalMailboxRequests() {
  if (!isRegistered || !registeredPhone) return;
  const cleanMe = cleanBdPhone(registeredPhone);
  if (!cleanMe) return;
  const key = 'my_cash_pending_requests_' + cleanMe;
  try {
    const pending = JSON.parse(localStorage.getItem(key) || '[]');
    if (pending.length > 0) {
      pending.forEach(req => {
        if (!incomingRequests.some(r => r.trx === req.trx)) {
          incomingRequests.unshift(req);
        }
      });
      localStorage.setItem('my_cash_requests', JSON.stringify(incomingRequests));
      localStorage.removeItem(key);
      playSmsTone();
      showToast(`📩 ${pending[0].from} থেকে রিকোয়েস্ট: ${pending[0].note}`);
    }
  } catch (e) {}

  const txKey = 'my_cash_pending_transfers_' + cleanMe;
  try {
    const incomingTx = JSON.parse(localStorage.getItem(txKey) || '[]');
    if (incomingTx.length > 0) {
      let addedAny = false;
      incomingTx.forEach(item => {
        if (!transactions.some(t => t.trx === item.trx)) {
          const amt = parseFloat(item.amount) || 0;
          if (amt > 0) {
            balance += amt;
            totalIncome += amt;
            transactions.unshift({
              id: 'tx_loc_' + Date.now(),
              type: 'add',
              title: `টাকা গ্রহণ (${item.from} থেকে)`,
              trx: item.trx,
              time: 'এইমাত্র লাইভ',
              amount: amt,
              fee: 0
            });
            addedAny = true;
          }
        }
      });
      localStorage.removeItem(txKey);
      if (addedAny) {
        localStorage.setItem('my_cash_balance', balance.toString());
        localStorage.setItem('my_cash_income', totalIncome.toString());
        localStorage.setItem('my_cash_transactions', JSON.stringify(transactions));
        saveCurrentAccountToVault();
        renderTransactions();
        updateBalanceDisplays();
        playSmsTone();
        showToast(`🎉 +৳ ${incomingTx[0].amount} টাকা এসেছে! (${incomingTx[0].from} থেকে)`);
      }
    }
  } catch (e) {}
}

const p2pChannel = (typeof BroadcastChannel !== 'undefined') ? new BroadcastChannel('my_cash_p2p') : null;
if (p2pChannel) {
  p2pChannel.onmessage = (ev) => {
    if (!isRegistered || !registeredPhone) return;
    const cleanMe = cleanBdPhone(registeredPhone);
    if (ev.data && ev.data.to === cleanMe) {
      renderIncomingRequests();
    }
  };
}

setInterval(() => {
  if (isRegistered && registeredPhone) {
    syncLocalMailboxRequests();
  }
}, 2500);

window.addEventListener('storage', (e) => {
  if (!isRegistered || !registeredPhone) return;
  const cleanMe = cleanBdPhone(registeredPhone);
  if (e.key === 'my_cash_pending_requests_' + cleanMe || e.key === 'my_cash_pending_transfers_' + cleanMe) {
    renderIncomingRequests();
  }
});

function renderIncomingRequests() {
  syncLocalMailboxRequests();
  const box = document.getElementById('incoming-requests-box');
  if (!box) return;
  if (!incomingRequests || incomingRequests.length === 0) {
    box.style.display = 'none';
    box.innerHTML = '';
    return;
  }
  box.style.display = 'flex';
  box.innerHTML = incomingRequests.map((req, idx) => {
    const isInfo = req.note && req.note.includes('মোবাইল রিচার্জ');
    return `
    <div style="background: ${isInfo ? '#ECFDF5' : '#FEF3C7'}; border: 1.5px solid ${isInfo ? '#10B981' : '#F59E0B'}; border-radius: 14px; padding: 12px 14px; display: flex; justify-content: space-between; align-items: center; gap: 10px; box-shadow: 0 4px 12px rgba(0, 0, 0, 0.08);">
      <div style="flex: 1;">
        <div style="font-size: 12px; font-weight: 800; color: ${isInfo ? '#065F46' : '#92400E'}; display: flex; align-items: center; gap: 6px;">
          <i class="fa-solid ${isInfo ? 'fa-mobile-screen-button' : 'fa-bell'}" style="color: ${isInfo ? '#10B981' : '#D97706'};"></i>
          <span>${isInfo ? 'রিচার্জ নোটিফিকেশন' : 'নতুন রিকোয়েস্ট'} (${req.from})</span>
        </div>
        <div style="font-size: 11px; color: ${isInfo ? '#047857' : '#78350F'}; margin-top: 3px; line-height: 1.35;">${req.note}</div>
      </div>
      <div style="display: flex; align-items: center; gap: 6px;">
        ${isInfo ? '' : `<button onclick="payIncomingRequest(${idx})" style="background: var(--primary); color: white; border: none; padding: 6px 10px; border-radius: 8px; font-size: 11px; font-weight: 700; cursor: pointer; white-space: nowrap;">পাঠান</button>`}
        <button onclick="dismissIncomingRequest(${idx})" style="background: rgba(0,0,0,0.08); color: ${isInfo ? '#065F46' : '#78350F'}; border: none; width: 24px; height: 24px; border-radius: 50%; font-size: 12px; cursor: pointer;">
          ✕
        </button>
      </div>
    </div>
  `}).join('');
}

function payIncomingRequest(idx) {
  const req = incomingRequests[idx];
  if (!req) return;
  openModal('modal-send-money');
  const recInp = document.getElementById('sm-recipient');
  const amtInp = document.getElementById('sm-amount');
  if (recInp) recInp.value = req.from;
  if (amtInp && req.reqAmount > 0) {
    amtInp.value = req.reqAmount;
    updateSmFee();
  }
  dismissIncomingRequest(idx);
}

function dismissIncomingRequest(idx) {
  incomingRequests.splice(idx, 1);
  localStorage.setItem('my_cash_requests', JSON.stringify(incomingRequests));
  renderIncomingRequests();
}

function handleIncomingFbTx(docId, txData, cleanPhone) {
  const processedKey = 'fb_tx_' + cleanPhone + '_' + docId;
  if (localStorage.getItem(processedKey)) return;
  localStorage.setItem(processedKey, 'true');

  if (txData.amount > 0 && txData.from !== cleanPhone && (txData.type === 'send' || txData.type === 'payment' || !txData.type)) {
    try {
      const pList = JSON.parse(localStorage.getItem('mycash_processed_trx') || '[]');
      if (txData.trx && !pList.includes(txData.trx)) {
        pList.push(txData.trx);
        localStorage.setItem('mycash_processed_trx', JSON.stringify(pList));
      }
    } catch (e) {}

    const alreadyExists = transactions.some(t => t.trx === txData.trx);
    if (!alreadyExists) {
      const amt = parseFloat(txData.amount) || 0;
      if (amt > 0) {
        lastLocalTxAt = Date.now();
        balance += amt;
        totalIncome += amt;
        localStorage.setItem('my_cash_balance', balance.toString());
        localStorage.setItem('my_cash_income', totalIncome.toString());
      }
      transactions.unshift({
        id: docId,
        type: 'add',
        title: `টাকা গ্রহণ (${txData.from} থেকে)`,
        trx: txData.trx || ('9FB' + Math.random().toString(36).substring(2, 8).toUpperCase()),
        time: 'এইমাত্র লাইভ',
        amount: amt,
        fee: 0
      });
      localStorage.setItem('my_cash_transactions', JSON.stringify(transactions));
      saveCurrentAccountToVault();
      renderTransactions();
      updateBalanceDisplays();
      playSmsTone();
      showToast(`🎉 +৳ ${amt} টাকা এসেছে! (${txData.from} থেকে)`);

      if (firebaseDb && amt > 0) {
        firebaseDb.collection('users').doc(cleanPhone).set({
          phone: cleanPhone,
          name: registeredName || 'Abidur Rahman',
          balance: balance,
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          pin: registeredPin,
          updatedAt: firebase.firestore.FieldValue.serverTimestamp()
        }, { merge: true }).catch(() => {});
      }
    }
  } else if ((txData.type === 'request' || (txData.amount === 0 && txData.note)) && txData.from !== cleanPhone) {
    try {
      const pList = JSON.parse(localStorage.getItem('mycash_processed_trx') || '[]');
      if (txData.trx && !pList.includes(txData.trx)) {
        pList.push(txData.trx);
        localStorage.setItem('mycash_processed_trx', JSON.stringify(pList));
      }
    } catch (e) {}

    const alreadyExists = transactions.some(t => t.trx === txData.trx);
    if (!alreadyExists) {
      const amtMatch = txData.note.match(/৳\s*([\d,.]+)/);
      const parsedReqAmt = amtMatch ? parseFloat(amtMatch[1].replace(/,/g, '')) : 0;

      incomingRequests.unshift({
        from: txData.from,
        note: txData.note,
        trx: txData.trx,
        reqAmount: parsedReqAmt
      });
      localStorage.setItem('my_cash_requests', JSON.stringify(incomingRequests));
      renderIncomingRequests();

      transactions.unshift({
        id: docId,
        type: 'payment',
        title: `${txData.note} (${txData.from})`,
        trx: txData.trx || ('9SB' + Math.random().toString(36).substring(2, 8).toUpperCase()),
        time: 'এইমাত্র রিকোয়েস্ট',
        amount: 0,
        fee: 0
      });
      localStorage.setItem('my_cash_transactions', JSON.stringify(transactions));
      saveCurrentAccountToVault();
      renderTransactions();
      playSmsTone();
      showToast(`📩 ${txData.from} থেকে রিকোয়েস্ট: ${txData.note}`);
    }
  }
}

function bindFirebaseLiveSync(cleanPhone, isNewReg = false) {
  if (!firebaseDb || !cleanPhone) return;

  if (fbUnsubUser) { try { fbUnsubUser(); } catch (e) {} fbUnsubUser = null; }
  if (fbUnsubTx) { try { fbUnsubTx(); } catch (e) {} fbUnsubTx = null; }
  if (fbPollInterval) { clearInterval(fbPollInterval); fbPollInterval = null; }

  const userRef = firebaseDb.collection('users').doc(cleanPhone);

  let fbSyncErrorShown = false;

  const syncNow = (manual = false) => {
    if (!isRegistered) return;
    syncLocalMailboxRequests();
    firebaseDb.collection('transactions')
      .where('to', '==', cleanPhone)
      .get()
      .then(snap => {
        let newCount = 0;
        snap.forEach(doc => {
          const pKey = 'fb_tx_' + cleanPhone + '_' + doc.id;
          if (!localStorage.getItem(pKey)) newCount++;
          handleIncomingFbTx(doc.id, doc.data(), cleanPhone);
        });
        if (manual) {
          showToast(newCount > 0 ? `🎉 ${newCount}টি নতুন লেনদেন রিসিভ হয়েছে!` : '✓ লাইভ সিঙ্ক আপ-টু-ডেট আছে');
        }
      }).catch(err => {
        console.warn('Firestore sync error:', err);
        if (manual || !fbSyncErrorShown) {
          fbSyncErrorShown = true;
          showToast(`⚠️ Firebase সিঙ্ক ত্রুটি: ${err.code || err.message || 'Firestore Rules চেক করুন'}`);
        }
      });
  };

  window._activeFbSyncNow = syncNow;

  const attachListeners = () => {
    fbUnsubTx = firebaseDb.collection('transactions')
      .where('to', '==', cleanPhone)
      .onSnapshot(snapshot => {
        snapshot.docChanges().forEach(change => {
          if (change.type === 'added') {
            handleIncomingFbTx(change.doc.id, change.doc.data(), cleanPhone);
          }
        });
      }, err => {
        console.warn('Firestore snapshot error:', err);
        if (!fbSyncErrorShown) {
          fbSyncErrorShown = true;
          showToast(`⚠️ Firebase লাইভ লিসেনার ত্রুটি: ${err.code || err.message || 'Rules চেক করুন'}`);
        }
      });

    syncNow(false);
    fbPollInterval = setInterval(() => syncNow(false), 3000);
  };

  userRef.get().then(doc => {
    if (!doc.exists) {
      return userRef.set({
        phone: cleanPhone,
        name: registeredName || 'Abidur Rahman',
        balance: balance,
        totalIncome: totalIncome,
        totalExpense: totalExpense,
        pin: registeredPin,
        updatedAt: firebase.firestore.FieldValue.serverTimestamp()
      }, { merge: true }).then(() => {
        attachListeners();
      });
    } else if (isNewReg) {
      return userRef.set({
        phone: cleanPhone,
        name: registeredName || doc.data().name || 'Abidur Rahman',
        balance: balance,
        totalIncome: totalIncome,
        totalExpense: 0.00,
        pin: registeredPin,
        updatedAt: firebase.firestore.FieldValue.serverTimestamp()
      }, { merge: true }).then(() => {
        attachListeners();
      });
    } else {
      attachListeners();
    }
  }).catch(err => {
    console.warn('Firestore live init notice:', err);
    attachListeners();
  });
}

async function saveTransactionToFirebase({ type, title, trx, amount, fee = 0, isIncome = false }) {
  localStorage.setItem('my_cash_balance', balance.toString());
  localStorage.setItem('my_cash_income', totalIncome.toString());
  localStorage.setItem('my_cash_expense', totalExpense.toString());
  localStorage.setItem('my_cash_transactions', JSON.stringify(transactions));
  saveCurrentAccountToVault();

  if (!firebaseDb) return;
  const cleanPhone = cleanBdPhone(registeredPhone || '01712345678');
  try {
    const batch = firebaseDb.batch();
    const txDoc = firebaseDb.collection('transactions').doc();
    batch.set(txDoc, {
      from: isIncome ? type.toUpperCase() : cleanPhone,
      to: isIncome ? cleanPhone : type.toUpperCase(),
      type: type,
      title: title,
      trx: trx,
      amount: Math.abs(amount),
      fee: fee,
      isIncome: isIncome,
      userPhone: cleanPhone,
      timestamp: firebase.firestore.FieldValue.serverTimestamp()
    });

    const userRef = firebaseDb.collection('users').doc(cleanPhone);
    batch.set(userRef, {
      phone: cleanPhone,
      name: registeredName || 'Abidur Rahman',
      balance: balance,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      updatedAt: firebase.firestore.FieldValue.serverTimestamp()
    }, { merge: true });

    await batch.commit();
    console.log('✓ Firebase Cloud Firestore synced:', type, trx);
  } catch (err) {
    console.warn('Firebase save notice:', err);
  }
}

async function broadcastTransactionToCloud(senderPhone, recipientPhone, amount, trx, note, txType = 'send') {
  const cleanSender = cleanBdPhone(senderPhone);
  const cleanRecipient = cleanBdPhone(recipientPhone);

  if (txType === 'request' || (amount === 0 && note && note.includes('রিকোয়েস্ট'))) {
    try {
      const mKey = 'my_cash_pending_requests_' + cleanRecipient;
      const mList = JSON.parse(localStorage.getItem(mKey) || '[]');
      const amtMatch = note ? note.match(/৳\s*([\d,.]+)/) : null;
      const parsedAmt = amtMatch ? parseFloat(amtMatch[1].replace(/,/g, '')) : 0;
      if (!mList.some(r => r.trx === trx)) {
        mList.unshift({
          from: cleanSender,
          note: note,
          trx: trx,
          reqAmount: parsedAmt
        });
        localStorage.setItem(mKey, JSON.stringify(mList));
      }
    } catch (e) {}
  } else if (amount > 0 && cleanRecipient.length === 11) {
    try {
      const tKey = 'my_cash_pending_transfers_' + cleanRecipient;
      const tList = JSON.parse(localStorage.getItem(tKey) || '[]');
      if (!tList.some(t => t.trx === trx)) {
        tList.unshift({
          from: cleanSender,
          amount: amount,
          trx: trx,
          note: note || ''
        });
        localStorage.setItem(tKey, JSON.stringify(tList));
      }
    } catch (e) {}
  }

  if (p2pChannel && cleanRecipient.length === 11) {
    try { p2pChannel.postMessage({ to: cleanRecipient, trx, amount }); } catch (e) {}
  }

  if (firebaseDb) {
    const txPayload = {
      from: cleanSender,
      to: cleanRecipient,
      type: txType,
      title: txType === 'request' ? `Money Request to ${cleanRecipient}` : `Send Money to ${cleanRecipient}`,
      amount: amount,
      trx: trx,
      note: note || 'Send Money Transfer',
      userPhone: cleanSender,
      timestamp: firebase.firestore.FieldValue.serverTimestamp()
    };

    try {
      const batch = firebaseDb.batch();
      const txDoc = firebaseDb.collection('transactions').doc();
      batch.set(txDoc, txPayload);

      if (amount > 0) {
        const senderRef = firebaseDb.collection('users').doc(cleanSender);
        batch.set(senderRef, {
          phone: cleanSender,
          name: registeredName || 'Abidur Rahman',
          balance: Math.max(0, balance),
          totalIncome: totalIncome,
          totalExpense: totalExpense,
          updatedAt: firebase.firestore.FieldValue.serverTimestamp()
        }, { merge: true });
      }

      await batch.commit();
      console.log('Firebase Cloud Firestore: Transaction committed successfully');
      if (txType !== 'request') {
        showToast(`✓ Firebase লাইভে TrxID ${trx} সেভ হয়েছে!`);
      }
      return true;
    } catch (fbErr) {
      console.warn('Firebase batch fallback to tx-only:', fbErr);
      try {
        await firebaseDb.collection('transactions').add(txPayload);
        return true;
      } catch (txErr) {
        console.error('Firebase tx write error:', txErr);
        if (txType !== 'request') {
          showToast(`Firebase নোটিশ: ${txErr.message || 'কানেকশন/রুলস চেক করুন'}`);
        }
        return false;
      }
    }
  }
  return false;
}

function openAiChatModal() {
  openModal('modal-ai-chat');
}

function handleAiKeyPress(e) {
  if (e.key === 'Enter') sendAiMessage();
}

function sendAiQuickMessage(text) {
  document.getElementById('ai-chat-input').value = text;
  sendAiMessage();
}

function sendAiMessage() {
  const input = document.getElementById('ai-chat-input');
  const text = input.value.trim();
  if (!text) return;

  const container = document.getElementById('ai-chat-messages');

  const userBubble = document.createElement('div');
  userBubble.style.cssText = 'align-self: flex-end; max-width: 80%; background: var(--primary); color: white; padding: 10px 14px; border-radius: 14px 14px 2px 14px; font-size: 13px; margin-bottom: 4px;';
  userBubble.textContent = text;
  container.appendChild(userBubble);

  input.value = '';
  container.scrollTop = container.scrollHeight;

  setTimeout(() => {
    const botBubble = document.createElement('div');
    botBubble.style.cssText = 'align-self: flex-start; max-width: 85%; background: var(--primary-surface); color: var(--primary-dark); padding: 10px 14px; border-radius: 14px 14px 14px 2px; font-size: 13px; line-height: 1.45; border: 1px solid var(--primary-border);';

    const reply = generateAiAnswer(text);
    botBubble.innerHTML = reply;
    container.appendChild(botBubble);
    container.scrollTop = container.scrollHeight;
  }, 500);
}

function generateAiAnswer(q) {
  const lower = q.toLowerCase();
  const currentBal = `৳ ${balance.toLocaleString('en-US', {minimumFractionDigits: 2})}`;
  const expense = `৳ ${totalExpense.toLocaleString('en-US', {minimumFractionDigits: 2})}`;
  const income = `৳ ${totalIncome.toLocaleString('en-US', {minimumFractionDigits: 2})}`;

  if (lower.includes('ব্যালেন্স') || lower.includes('balance') || lower.includes('টাকা আছে')) {
    return `💰 আপনার অ্যাকাউন্টের বর্তমান ব্যালেন্স হলো <b>${currentBal}</b>। এটি ব্যবহারের জন্য সম্পূর্ণ প্রস্তুত।`;
  }
  if (lower.includes('ক্যাশ আউট') || lower.includes('cash out') || lower.includes('চার্জ') || lower.includes('fee')) {
    return `🏧 My Cash-এ ক্যাশ আউট চার্জ মাত্র <b>১% (১.০০%)</b>! অর্থাৎ প্রতি ১,০০০ টাকায় মাত্র <b>৳ ১০</b> চার্জ কাটা হয়। আপনার বর্তমান ব্যালেন্স থেকে সর্বোচ্চ ${currentBal} পর্যন্ত ক্যাশ আউট সম্ভব।`;
  }
  if (lower.includes('খরচ') || lower.includes('ব্যয়') || lower.includes('expense')) {
    return `📊 এই মাসে আপনার মোট ব্যয় হয়েছে <b>${expense}</b> এবং মোট আয় বা ক্রেডিট হয়েছে <b>${income}</b>। আপনার আর্থিক অবস্থা বেশ ভালো ও ব্যালেন্সড রয়েছে!`;
  }
  if (lower.includes('বাঁচানো') || lower.includes('সঞ্চয়') || lower.includes('পরামর্শ') || lower.includes('tips') || lower.includes('save')) {
    return `💡 <b>সঞ্চয়ের সহজ ৩টি টিপস:</b><br>
    ১. প্রতি মাসে আয় করার সাথে সাথে ১০-২০% টাকা সেভিংস ডিপিএসে রাখুন।<br>
    ২. খাদ্য ও বাইরের বিনোদন খরচে মাসিক বাজেট সেট করুন।<br>
    ৩. কেনাকাটার সময় My Cash ভাউচার কুপন ব্যবহার করে ক্যাশব্যাক লুফে নিন!`;
  }
  if (lower.includes('send') || lower.includes('সেন্ড মানি')) {
    return `✉️ প্রিয় ৫টি নম্বরে সেন্ড মানি একদম <b>ফ্রি (৳ ০.০০)</b>! অন্য যেকোনো নম্বরে ৫০০ টাকার উপরে সেন্ড করলে চার্জ মাত্র ৳ ৫।`;
  }
  return `🤖 আমি আপনার প্রশ্ন বুঝতে পেরেছি। আপনার অ্যাকাউন্টে বর্তমানে <b>${currentBal}</b> ব্যালেন্স রয়েছে। আপনি হোম স্ক্রিন থেকে সেন্ড মানি, ক্যাশ আউট (১% ফি), ইউটিলিটি বিল বা ভাউচার কুপন রিডিম করতে পারেন!`;
}

function onRechargePhoneInput() {
  const inp = document.getElementById('rc-phone');
  if (!inp) return;
  let num = inp.value.replace(/\D/g, '');
  if (num.length > 11) num = num.substring(0, 11);
  inp.value = num;

  const opSel = document.getElementById('rc-operator');
  const badge = document.getElementById('rc-op-badge');
  if (num.length >= 3) {
    const detected = detectOperatorFromPhone(num);
    if (detected && opSel) {
      opSel.value = detected;
      if (badge) {
        badge.style.color = 'var(--primary)';
        badge.textContent = `✓ ${BD_OPERATORS[detected].name} শনাক্ত হয়েছে`;
      }
    } else if (badge) {
      badge.style.color = 'var(--warning)';
      badge.textContent = 'অপরিচিত প্রিফিক্স! সঠিক ১১ সংখ্যার নম্বর দিন';
    }
  } else if (badge) {
    badge.style.color = 'var(--text-muted)';
    badge.textContent = 'নম্বর লিখলে সিম অপারেটর অটো-সিলেক্ট হবে';
  }
}

function submitRecharge() {
  const phone = cleanBdPhone(document.getElementById('rc-phone').value);
  const op = document.getElementById('rc-operator').value;
  const amount = parseFloat(document.getElementById('rc-amount').value) || 0;
  const pin = document.getElementById('rc-pin').value.trim();

  if (phone.length !== 11 || !/^01[3-9]\d{8}$/.test(phone)) {
    showToast('সঠিক ১১-সংখ্যার মোবাইল নম্বর দিন (যেমন: 017XXXXXXXX)');
    return;
  }
  if (amount < 10 || amount > balance) {
    showToast(amount < 10 ? 'সর্বনিম্ন রিচার্জ ৳ ১০!' : 'অপর্যাপ্ত ব্যালেন্স!');
    return;
  }
  if (pin.length !== 5 || pin !== registeredPin) {
    showToast('ভুল পিন! রেজিস্ট্রেশনের সময় সেট করা ৫-সংখ্যার পিন দিন');
    return;
  }

  balance -= amount;
  totalExpense += amount;
  const trx = '9R' + Math.random().toString(36).substring(2, 8).toUpperCase();
  transactions.unshift({
    id: 'tx_' + Date.now(),
    type: 'recharge',
    title: `Mobile Recharge (${op} - ${phone})`,
    trx: trx,
    time: 'আজকে',
    amount: -amount,
    fee: 0
  });

  renderTransactions();
  updateBalanceDisplays();
  saveTransactionToFirebase({
    type: 'recharge',
    title: `Mobile Recharge (${op} - ${phone})`,
    trx: trx,
    amount: amount,
    fee: 0,
    isIncome: false
  });

  if (phone !== cleanBdPhone(registeredPhone)) {
    broadcastTransactionToCloud(registeredPhone, phone, 0, trx, `মোবাইল রিচার্জ ৳ ${amount} (${op}) সফলভাবে সম্পন্ন হয়েছে!`);
  }

  closeModal('modal-recharge');
  showToast(`📱 ${phone} (${op}) নম্বরে ৳ ${amount} মোবাইল রিচার্জ সফল হয়েছে!`);
}

async function submitRequestMoney() {
  const phone = cleanBdPhone(document.getElementById('req-phone').value);
  const amount = parseFloat(document.getElementById('req-amount').value) || 0;
  const note = document.getElementById('req-note').value.trim();

  if (phone.length !== 11 || !/^01[3-9]\d{8}$/.test(phone)) {
    showToast('সঠিক ১১-সংখ্যার মোবাইল নম্বর দিন (যেমন: 018XXXXXXXX)');
    return;
  }
  if (phone === cleanBdPhone(registeredPhone)) {
    showToast('নিজের নম্বরে মানি রিকোয়েস্ট পাঠানো যাবে না!');
    return;
  }
  if (amount <= 0) {
    showToast('অনুরোধের টাকার পরিমাণ দিন');
    return;
  }

  const trx = '9RM' + Math.random().toString(36).substring(2, 8).toUpperCase();
  const reqNote = `টাকা রিকোয়েস্ট: ৳ ${amount}${note ? ' (' + note + ')' : ''}`;

  transactions.unshift({
    id: 'tx_req_' + Date.now(),
    type: 'request',
    title: `টাকা রিকোয়েস্ট পাঠানো হয়েছে (${phone} • ৳${amount})`,
    trx: trx,
    time: 'এইমাত্র',
    amount: 0,
    fee: 0
  });
  localStorage.setItem('my_cash_transactions', JSON.stringify(transactions));
  renderTransactions();

  document.getElementById('req-phone').value = '';
  closeModal('modal-request-money');

  const synced = await broadcastTransactionToCloud(registeredPhone, phone, 0, trx, reqNote, 'request');
  showToast(
    synced
      ? `📩 ${phone} নম্বরে ৳ ${amount} এর মানি রিকোয়েস্ট Firebase-এ পাঠানো হয়েছে!`
      : `📩 ${phone} নম্বরে ৳ ${amount} এর মানি রিকোয়েস্ট পাঠানো হয়েছে (লোকাল/অফলাইন)!`
  );
}

let splitFriends = [
  { id: 'f_1', name: 'সাকিব', phone: '01911-234567', selected: true },
  { id: 'f_2', name: 'রাকিব', phone: '01733-445566', selected: true },
  { id: 'f_3', name: 'তানভীর', phone: '01822-334455', selected: true }
];

function toggleSplitFriend(id) {
  const f = splitFriends.find(item => item.id === id);
  if (f) {
    f.selected = !f.selected;
    renderSplitFriendsUI();
    calculateSplitBill();
  }
}

function addCustomSplitFriend() {
  const phoneInput = document.getElementById('split-custom-phone');
  const phone = phoneInput.value.trim();
  const cleanPhone = cleanBdPhone(phone);
  if (!cleanPhone || cleanPhone.length !== 11 || !/^01[3-9]\d{8}$/.test(cleanPhone)) {
    showToast('সঠিক ১১-সংখ্যার মোবাইল নম্বর দিন (যেমন: 018XXXXXXXX)');
    return;
  }
  const newId = 'f_' + Date.now();
  splitFriends.push({
    id: newId,
    name: 'বন্ধু',
    phone: cleanPhone,
    selected: true
  });
  phoneInput.value = '';
  renderSplitFriendsUI();
  calculateSplitBill();
  showToast(`✓ ${cleanPhone} নম্বরটি স্প্লিট তালিকায় যুক্ত হয়েছে`);
}

function removeSplitFriend(e, id) {
  e.stopPropagation();
  splitFriends = splitFriends.filter(item => item.id !== id);
  renderSplitFriendsUI();
  calculateSplitBill();
  showToast('নম্বরটি তালিকা থেকে মুছে ফেলা হয়েছে');
}

function clearAllSplitFriends() {
  splitFriends = [];
  renderSplitFriendsUI();
  calculateSplitBill();
  showToast('সব নম্বর তালিকা থেকে মুছে ফেলা হয়েছে');
}

function renderSplitFriendsUI() {
  const container = document.getElementById('split-friends-list');
  if (!container) return;
  container.innerHTML = '';

  if (splitFriends.length === 0) {
    container.innerHTML = '<div style="font-size: 12px; color: var(--text-secondary); text-align: center; padding: 10px; background: var(--surface); border: 1px dashed var(--card-border); border-radius: 10px;">কোনো বন্ধু যুক্ত নেই। নিচে মোবাইল নম্বর দিয়ে "+ যোগ করুন" চাপুন।</div>';
    return;
  }

  splitFriends.forEach(f => {
    const row = document.createElement('div');
    row.id = `sf-${f.id}`;
    row.className = `split-friend-row ${f.selected ? 'active-friend' : ''}`;
    row.onclick = () => toggleSplitFriend(f.id);
    row.style.cssText = `display: flex; justify-content: space-between; align-items: center; padding: 8px 12px; border-radius: 10px; cursor: pointer; transition: 0.2s; ${
      f.selected
        ? 'border: 1.5px solid var(--primary); background: var(--primary-surface);'
        : 'border: 1px solid var(--card-border); background: var(--surface); opacity: 0.6;'
    }`;

    row.innerHTML = `
      <div style="display: flex; align-items: center; gap: 8px;">
        <i class="fa-solid ${f.selected ? 'fa-circle-check' : 'fa-circle'}" style="color: ${f.selected ? 'var(--primary)' : 'var(--text-muted)'};"></i>
        <span style="font-weight: 700; font-size: 13px; color: var(--text-primary);">${f.name} (${f.phone})</span>
      </div>
      <div style="display: flex; align-items: center; gap: 8px;">
        <span class="sf-share-badge" style="font-weight: 800; font-size: 12px; color: ${f.selected ? 'var(--primary)' : 'var(--text-muted)'};">
          ${f.selected ? 'যুক্ত' : 'বাদ দেওয়া'}
        </span>
        <button onclick="removeSplitFriend(event, '${f.id}')" title="তালিকা থেকে মুছুন" style="background: none; border: none; color: var(--text-muted); font-size: 14px; cursor: pointer; padding: 2px 4px;">
          <i class="fa-solid fa-xmark"></i>
        </button>
      </div>
    `;
    container.appendChild(row);
  });
}

function calculateSplitBill() {
  const total = parseFloat(document.getElementById('split-total-amount').value) || 0;
  const selectedFriends = splitFriends.filter(f => f.selected);

  if (selectedFriends.some(f => !isValidBdPhone(f.phone))) {
    showToast('সব বন্ধুর নম্বর অবশ্যই ১১ সংখ্যার হতে হবে (01XXXXXXXXX)!');
    return;
  }

  const totalPeople = selectedFriends.length + 1;
  const perPerson = totalPeople > 0 ? (total / totalPeople) : 0;

  const perPersonEl = document.getElementById('split-per-person');
  const summaryEl = document.getElementById('split-summary-txt');
  if (perPersonEl) perPersonEl.textContent = `৳ ${perPerson.toLocaleString('en-US', {minimumFractionDigits: 2, maximumFractionDigits: 2})}`;
  if (summaryEl) summaryEl.textContent = `আপনি সহ ${totalPeople} জন সদস্য • মোট ৳ ${total.toLocaleString('en-US')}`;

  document.querySelectorAll('.sf-share-badge').forEach((el, idx) => {
    if (splitFriends[idx] && splitFriends[idx].selected) {
      el.textContent = `৳ ${perPerson.toFixed(2)}`;
    }
  });
}

function submitSplitBillRequest() {
  const eventName = document.getElementById('split-event-name').value.trim();
  const total = parseFloat(document.getElementById('split-total-amount').value) || 0;
  const selectedFriends = splitFriends.filter(f => f.selected);

  if (total <= 0) {
    showToast('মোট বিলের পরিমাণ লিখুন!');
    return;
  }

  if (selectedFriends.length === 0) {
    showToast('কমপক্ষে ১ জন বন্ধুকে নির্বাচন করুন');
    return;
  }

  if (selectedFriends.some(f => !isValidBdPhone(f.phone))) {
    showToast('সব বন্ধুর নম্বর অবশ্যই ১১ সংখ্যার হতে হবে (01XXXXXXXXX)!');
    return;
  }

  const totalPeople = selectedFriends.length + 1;
  const perPerson = (total / totalPeople).toFixed(2);

  selectedFriends.forEach(f => {
    const trx = '9SB' + Math.random().toString(36).substring(2, 8).toUpperCase();
    broadcastTransactionToCloud(registeredPhone, f.phone, 0, trx, `বিল স্প্লিট রিকোয়েস্ট: ${eventName} - আপনার অংশ ৳ ${perPerson}`, 'request');
  });

  document.getElementById('split-total-amount').value = '';
  const customPhoneEl = document.getElementById('split-custom-phone');
  if (customPhoneEl) customPhoneEl.value = '';

  splitFriends = [
    { id: 'f_1', name: 'সাকিব', phone: '01911-234567', selected: true },
    { id: 'f_2', name: 'রাকিব', phone: '01733-445566', selected: true },
    { id: 'f_3', name: 'তানভীর', phone: '01822-334455', selected: true }
  ];
  renderSplitFriendsUI();
  calculateSplitBill();

  closeModal('modal-split-bill');
  showToast(`🍕 "${eventName}" বিল থেকে ${selectedFriends.length} জন নির্দিষ্ট বন্ধুর কাছে ৳ ${perPerson} করে রিকোয়েস্ট পাঠানো হয়েছে!`);
}

function renderTransactions() {
  const list = document.getElementById('home-tx-list');
  if (!list) return;

  let html = '';
  transactions.slice(0, 3).forEach(tx => {
    const isPositive = tx.amount > 0;
    const isReq = tx.type === 'request';
    const icon = isReq ? 'fa-hand-holding-dollar' :
                 tx.type === 'send' ? 'fa-paper-plane' :
                 tx.type === 'cashout' ? 'fa-money-bill-wave' :
                 tx.type === 'recharge' ? 'fa-mobile-screen-button' :
                 tx.type === 'payment' ? 'fa-bag-shopping' : 'fa-credit-card';

    html += `
      <div style="background: var(--surface); border: 1px solid var(--card-border); border-radius: 14px; padding: 12px 14px; display: flex; align-items: center; margin-bottom: 8px;">
        <div style="width: 40px; height: 40px; border-radius: 12px; background: var(--primary-surface); color: var(--primary); display: flex; align-items: center; justify-content: center; font-size: 16px; margin-right: 12px;">
          <i class="fa-solid ${icon}"></i>
        </div>
        <div style="flex: 1;">
          <div style="font-size: 13px; font-weight: 700; color: var(--text-primary);">${tx.title}</div>
          <div style="font-size: 11px; color: var(--text-secondary);">TrxID: ${tx.trx} • ${tx.time}</div>
        </div>
        <div style="font-size: ${isReq ? '12px' : '14px'}; font-weight: 800; color: ${isReq ? 'var(--warning)' : (isPositive ? 'var(--income)' : 'var(--text-primary)')};">
          ${isReq ? 'রিকোয়েস্ট' : `${isPositive ? '+' : '−'} ৳ ${Math.abs(tx.amount).toLocaleString('en-US')}`}
        </div>
      </div>
    `;
  });
  list.innerHTML = html;
  const stmtModal = document.getElementById('modal-statement');
  if (stmtModal && stmtModal.style.display === 'flex') {
    renderStatement('all');
  }
}

function renderStatement(filter) {
  const list = document.getElementById('statement-tx-list');
  if (!list) return;

  ['all', 'send', 'cashout', 'recharge', 'payment'].forEach(f => {
    const el = document.getElementById('filter-' + f);
    if (el) {
      if (f === filter) el.classList.add('active');
      else el.classList.remove('active');
    }
  });

  let filtered = transactions;
  if (filter !== 'all') {
    filtered = transactions.filter(t => t.type === filter);
  }

  let html = '';
  filtered.forEach(tx => {
    const isPositive = tx.amount > 0;
    const isReq = tx.type === 'request';
    const icon = isReq ? 'fa-hand-holding-dollar' :
                 tx.type === 'send' ? 'fa-paper-plane' :
                 tx.type === 'cashout' ? 'fa-money-bill-wave' :
                 tx.type === 'recharge' ? 'fa-mobile-screen-button' :
                 tx.type === 'payment' ? 'fa-bag-shopping' : 'fa-credit-card';

    html += `
      <div style="background: var(--surface); border: 1px solid var(--card-border); border-radius: 14px; padding: 12px 14px; display: flex; align-items: center; margin-bottom: 8px;">
        <div style="width: 38px; height: 38px; border-radius: 10px; background: var(--primary-surface); color: var(--primary); display: flex; align-items: center; justify-content: center; font-size: 15px; margin-right: 12px;">
          <i class="fa-solid ${icon}"></i>
        </div>
        <div style="flex: 1;">
          <div style="font-size: 13px; font-weight: 700; color: var(--text-primary);">${tx.title}</div>
          <div style="font-size: 11px; color: var(--text-secondary);">TrxID: ${tx.trx} • ${tx.time}</div>
        </div>
        <div style="font-size: ${isReq ? '12px' : '14px'}; font-weight: 800; color: ${isReq ? 'var(--warning)' : (isPositive ? 'var(--income)' : 'var(--text-primary)')};">
          ${isReq ? 'রিকোয়েস্ট' : `${isPositive ? '+' : '−'} ৳ ${Math.abs(tx.amount).toLocaleString('en-US')}`}
        </div>
      </div>
    `;
  });
  list.innerHTML = html || '<div style="text-align: center; padding: 20px; color: var(--text-secondary);">কোনো লেনদেন পাওয়া যায়নি</div>';
}

function filterTx(type) {
  renderStatement(type);
}

let currentScannedBanglaQr = null;
let currentMyBanglaQrPayload = '';

function crc16Ccitt(str) {
  let crc = 0xFFFF;
  const bytes = new TextEncoder().encode(str);
  for (let i = 0; i < bytes.length; i++) {
    crc ^= (bytes[i] & 0xFF) << 8;
    for (let j = 0; j < 8; j++) {
      crc = (crc & 0x8000) ? (((crc << 1) ^ 0x1021) & 0xFFFF) : ((crc << 1) & 0xFFFF);
    }
  }
  return crc.toString(16).toUpperCase().padStart(4, '0');
}

function emvTlv(tag, val) {
  return tag + String(val.length).padStart(2, '0') + val;
}

function buildBanglaQrPayload({ phone, name, amount = 0, accountType = 'PERSONAL', city = 'Dhaka' }) {
  const cleanPhone = (phone || '01712345678').replace(/\D/g, '') || '01712345678';
  const asciiName = (name || 'My Cash User').replace(/[^\x20-\x7E]/g, '').trim().slice(0, 25) || 'My Cash User';
  const mai = emvTlv('00', 'bd.banglaqr') + emvTlv('01', cleanPhone) + emvTlv('02', accountType);
  let payload = emvTlv('00', '01') + emvTlv('01', amount > 0 ? '12' : '11') + emvTlv('26', mai) + emvTlv('52', '5999') + emvTlv('53', '050');
  if (amount > 0) {
    const amtStr = Number(amount) === Math.floor(Number(amount)) ? String(Math.floor(Number(amount))) : Number(amount).toFixed(2);
    payload += emvTlv('54', amtStr);
  }
  payload += emvTlv('58', 'BD') + emvTlv('59', asciiName) + emvTlv('60', city) + '6304';
  return payload + crc16Ccitt(payload);
}

function parseEmvTlvMap(data) {
  const map = {};
  let i = 0;
  while (i + 4 <= data.length) {
    const tag = data.slice(i, i + 2);
    const len = parseInt(data.slice(i + 2, i + 4), 10);
    if (isNaN(len) || len < 0 || i + 4 + len > data.length) break;
    map[tag] = data.slice(i + 4, i + 4 + len);
    i += 4 + len;
  }
  return map;
}

function parseBanglaQrPayload(raw) {
  const s = (raw || '').trim();
  if (!s) return null;
  if (s.startsWith('0002')) {
    const top = parseEmvTlvMap(s);
    if (!Object.keys(top).length) return null;
    let isValidCrc = false;
    const crcIdx = s.lastIndexOf('6304');
    if (crcIdx !== -1 && crcIdx + 8 === s.length) {
      isValidCrc = crc16Ccitt(s.slice(0, crcIdx + 4)) === s.slice(crcIdx + 4).toUpperCase();
    }
    let guid = 'bd.banglaqr', accountNumber = '01700000000', accountType = 'MERCHANT';
    for (const t of ['26', '27', '28', '29']) {
      if (top[t]) {
        const sub = parseEmvTlvMap(top[t]);
        guid = sub['00'] || guid;
        accountNumber = sub['01'] || accountNumber;
        accountType = sub['02'] || accountType;
        break;
      }
    }
    const amount = top['54'] ? parseFloat(top['54']) : 0;
    return {
      raw: s,
      guid,
      accountNumber,
      accountType,
      merchantName: top['59'] || 'Bangla QR Merchant',
      city: top['60'] || 'Dhaka',
      amount: isNaN(amount) ? 0 : amount,
      isDynamic: top['01'] === '12' || amount > 0,
      isValidCrc
    };
  }
  const digits = s.replace(/\D/g, '');
  if (digits.length === 11 && digits.startsWith('01')) {
    return {
      raw: s,
      guid: 'bd.banglaqr',
      accountNumber: digits,
      accountType: 'PERSONAL',
      merchantName: `My Cash (${digits})`,
      city: 'Dhaka',
      amount: 0,
      isDynamic: false,
      isValidCrc: true
    };
  }
  return null;
}

const BQR_GF_EXP = new Array(512);
const BQR_GF_LOG = new Array(256).fill(0);
(function () {
  let x = 1;
  for (let i = 0; i < 255; i++) {
    BQR_GF_EXP[i] = x;
    BQR_GF_LOG[x] = i;
    x <<= 1;
    if (x & 0x100) x ^= 0x11D;
  }
  for (let i = 255; i < 512; i++) BQR_GF_EXP[i] = BQR_GF_EXP[i - 255];
})();

function bqrGfMul(a, b) {
  return (a === 0 || b === 0) ? 0 : BQR_GF_EXP[BQR_GF_LOG[a] + BQR_GF_LOG[b]];
}

function bqrRsEncode(data, ecCount) {
  let g = [1];
  for (let i = 0; i < ecCount; i++) {
    const next = new Array(g.length + 1).fill(0);
    for (let j = 0; j < g.length; j++) {
      next[j] ^= g[j];
      next[j + 1] ^= bqrGfMul(g[j], BQR_GF_EXP[i]);
    }
    g = next;
  }
  const res = data.concat(new Array(ecCount).fill(0));
  for (let i = 0; i < data.length; i++) {
    const c = res[i];
    if (c !== 0) {
      for (let j = 0; j < g.length; j++) res[i + j] ^= bqrGfMul(g[j], c);
    }
  }
  return res.slice(data.length);
}

function encodeBanglaQrMatrix(text) {
  const capM = [0, 14, 26, 42, 62, 84, 106, 122, 152, 180, 213];
  const ecSpecM = [
    null,
    [16, 26, 1], [28, 44, 1], [44, 70, 1], [32, 50, 2], [43, 67, 2],
    [27, 43, 4], [31, 49, 4], [38, 60, 2, 39, 61, 2], [36, 58, 3, 37, 59, 2], [43, 69, 4, 44, 70, 1]
  ];
  const alignCoords = [[], [], [6, 18], [6, 22], [6, 26], [6, 30], [6, 34], [6, 22, 38], [6, 24, 42], [6, 26, 46], [6, 28, 50]];
  const bytes = Array.from(new TextEncoder().encode(text));
  let ver = 1;
  while (ver <= 10 && bytes.length > capM[ver]) ver++;
  if (ver > 10) ver = 10;

  const spec = ecSpecM[ver];
  const blocks = [];
  let totalData = 0;
  for (let i = 0; i < spec.length; i += 3) {
    for (let k = 0; k < spec[i + 2]; k++) {
      blocks.push({ d: spec[i], e: spec[i + 1] - spec[i] });
      totalData += spec[i];
    }
  }

  const bits = [];
  const pushBits = (v, n) => { for (let i = n - 1; i >= 0; i--) bits.push((v >> i) & 1); };
  pushBits(4, 4);
  pushBits(Math.min(bytes.length, capM[ver]), ver <= 9 ? 8 : 16);
  for (let i = 0; i < Math.min(bytes.length, capM[ver]); i++) pushBits(bytes[i], 8);
  pushBits(0, Math.min(4, totalData * 8 - bits.length));
  while (bits.length % 8 !== 0) bits.push(0);

  const dataCws = [];
  for (let i = 0; i < bits.length; i += 8) {
    let v = 0;
    for (let j = 0; j < 8; j++) v = (v << 1) | bits[i + j];
    dataCws.push(v);
  }
  for (let p = 0; dataCws.length < totalData; p++) dataCws.push(p % 2 === 0 ? 0xEC : 0x11);

  let off = 0;
  const dBlks = [], eBlks = [];
  for (const b of blocks) {
    const s = dataCws.slice(off, off + b.d);
    off += b.d;
    dBlks.push(s);
    eBlks.push(bqrRsEncode(s, b.e));
  }
  const finalCws = [];
  const maxD = Math.max(...dBlks.map(b => b.length));
  for (let i = 0; i < maxD; i++) for (const b of dBlks) if (i < b.length) finalCws.push(b[i]);
  const maxE = Math.max(...eBlks.map(b => b.length));
  for (let i = 0; i < maxE; i++) for (const b of eBlks) if (i < b.length) finalCws.push(b[i]);

  const size = ver * 4 + 17;
  const grid = Array.from({ length: size }, () => new Array(size).fill(false));
  const isFunc = Array.from({ length: size }, () => new Array(size).fill(false));
  const setF = (r, c, v) => { if (r >= 0 && r < size && c >= 0 && c < size) { grid[r][c] = !!v; isFunc[r][c] = true; } };

  const drawFinder = (r0, c0) => {
    for (let dr = -1; dr <= 7; dr++) {
      for (let dc = -1; dc <= 7; dc++) {
        const r = r0 + dr, c = c0 + dc;
        if (r < 0 || r >= size || c < 0 || c >= size) continue;
        const inO = dr >= 0 && dr <= 6 && dc >= 0 && dc <= 6;
        setF(r, c, inO && (dr === 0 || dr === 6 || dc === 0 || dc === 6 || (dr >= 2 && dr <= 4 && dc >= 2 && dc <= 4)));
      }
    }
  };
  drawFinder(0, 0); drawFinder(0, size - 7); drawFinder(size - 7, 0);

  for (const r of alignCoords[ver]) {
    for (const c of alignCoords[ver]) {
      if ((r < 9 && c < 9) || (r < 9 && c >= size - 8) || (r >= size - 8 && c < 9)) continue;
      for (let dr = -2; dr <= 2; dr++) for (let dc = -2; dc <= 2; dc++) setF(r + dr, c + dc, Math.abs(dr) === 2 || Math.abs(dc) === 2 || (dr === 0 && dc === 0));
    }
  }
  for (let i = 8; i < size - 8; i++) { setF(6, i, i % 2 === 0); setF(i, 6, i % 2 === 0); }
  setF(size - 8, 8, true);
  for (let i = 0; i < 9; i++) if (i !== 6) { isFunc[8][i] = true; isFunc[i][8] = true; }
  for (let i = 0; i < 8; i++) { isFunc[8][size - 1 - i] = true; if (i < 7) isFunc[size - 1 - i][8] = true; }
  if (ver >= 7) {
    let rem = ver << 12;
    for (let i = 17; i >= 12; i--) if ((rem >> i) & 1) rem ^= 0x1F25 << (i - 12);
    const vb = (ver << 12) | rem;
    for (let i = 0; i < 18; i++) {
      const bit = ((vb >> i) & 1) !== 0;
      setF(Math.floor(i / 3), size - 11 + (i % 3), bit);
      setF(size - 11 + (i % 3), Math.floor(i / 3), bit);
    }
  }

  const allBits = [];
  for (const cw of finalCws) for (let i = 7; i >= 0; i--) allBits.push(((cw >> i) & 1) !== 0);
  let bi = 0, up = true;
  for (let col = size - 1; col >= 1; col -= 2) {
    if (col === 6) col--;
    for (let step = 0; step < size; step++) {
      const r = up ? (size - 1 - step) : step;
      for (let dc = 0; dc < 2; dc++) {
        const c = col - dc;
        if (!isFunc[r][c]) grid[r][c] = bi < allBits.length ? allBits[bi++] : false;
      }
    }
    up = !up;
  }

  const fmtData = 0;
  let fmtRem = fmtData << 10;
  for (let i = 14; i >= 10; i--) if ((fmtRem >> i) & 1) fmtRem ^= 0x537 << (i - 10);
  const fmt = ((fmtData << 10) | fmtRem) ^ 0x5412;
  const out = grid.map((row, r) => row.map((v, c) => isFunc[r][c] ? v : (((r + c) % 2 === 0) ? !v : v)));
  for (let i = 0; i <= 5; i++) { out[8][i] = ((fmt >> (14 - i)) & 1) !== 0; out[i][8] = ((fmt >> i) & 1) !== 0; }
  out[8][7] = ((fmt >> 8) & 1) !== 0; out[8][8] = ((fmt >> 7) & 1) !== 0; out[7][8] = ((fmt >> 6) & 1) !== 0;
  for (let i = 0; i < 7; i++) out[size - 1 - i][8] = ((fmt >> (14 - i)) & 1) !== 0;
  for (let i = 0; i < 8; i++) out[8][size - 8 + i] = ((fmt >> (7 - i)) & 1) !== 0;
  return out;
}

function renderMyBanglaQr() {
  const canvas = document.getElementById('bangla-qr-canvas');
  if (!canvas) return;
  const amtInput = document.getElementById('qr-dynamic-amount');
  const amt = amtInput ? (parseFloat(amtInput.value) || 0) : 0;
  currentMyBanglaQrPayload = buildBanglaQrPayload({
    phone: registeredPhone || '01712345678',
    name: registeredName || 'Abidur Rahman',
    amount: amt
  });
  const matrix = encodeBanglaQrMatrix(currentMyBanglaQrPayload);
  const ctx = canvas.getContext('2d');
  const n = matrix.length;
  const cell = canvas.width / n;
  ctx.fillStyle = '#FFFFFF';
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  ctx.fillStyle = '#0B2560';
  for (let r = 0; r < n; r++) {
    for (let c = 0; c < n; c++) {
      if (matrix[r][c]) {
        ctx.fillRect(c * cell, r * cell, Math.ceil(cell), Math.ceil(cell));
      }
    }
  }
  const badge = document.getElementById('qr-mode-badge');
  if (badge) {
    badge.textContent = amt > 0
      ? `ডাইনামিক বাংলা QR • ৳ ${amt.toLocaleString('en-US')}`
      : 'স্ট্যাটিক বাংলা QR • ইন্টারঅপারেবল (BDT 050)';
  }
  const prev = document.getElementById('qr-payload-preview');
  if (prev) prev.textContent = currentMyBanglaQrPayload;
}

function copyBanglaQrPayload() {
  if (!currentMyBanglaQrPayload) renderMyBanglaQr();
  if (navigator.clipboard && navigator.clipboard.writeText) {
    navigator.clipboard.writeText(currentMyBanglaQrPayload).then(() => {
      showToast('বাংলা QR (EMVCo) কোড কপি হয়েছে!');
    }).catch(() => showToast(currentMyBanglaQrPayload));
  } else {
    showToast('বাংলা QR কোড: ' + currentMyBanglaQrPayload.slice(0, 32) + '...');
  }
}

function scanDemoBanglaQr(name, phone, amount, type) {
  const payload = buildBanglaQrPayload({ phone, name, amount, accountType: type });
  const inp = document.getElementById('qr-scan-input');
  if (inp) inp.value = payload;
  parseAndPreviewBanglaQr();
}

function parseAndPreviewBanglaQr() {
  const raw = (document.getElementById('qr-scan-input')?.value || '').trim();
  const parsed = parseBanglaQrPayload(raw);
  if (!parsed) {
    showToast('সঠিক বাংলা QR কোড বা ১১ সংখ্যার নম্বর দিন!');
    return;
  }
  currentScannedBanglaQr = parsed;
  const box = document.getElementById('qr-scan-confirm-box');
  if (box) box.style.display = 'block';
  document.getElementById('qr-scanned-merchant').textContent = parsed.merchantName;
  document.getElementById('qr-scanned-meta').textContent = `${parsed.accountNumber} • ${parsed.city} (${parsed.accountType})`;
  const badge = document.getElementById('qr-scanned-badge');
  if (badge) {
    badge.textContent = parsed.isValidCrc ? 'বাংলা QR ✓' : 'CRC সতর্কতা';
    badge.style.background = parsed.isValidCrc ? '#D1FAE5' : '#FEF3C7';
    badge.style.color = parsed.isValidCrc ? '#059669' : '#D97706';
  }
  document.getElementById('qr-pay-amount').value = parsed.amount > 0 ? parsed.amount : '';
  document.getElementById('qr-pay-pin').value = '';
  const availEl = document.getElementById('qr-scanned-avail');
  if (availEl) availEl.textContent = `উপলব্ধ ব্যালেন্স: ৳ ${balance.toLocaleString('en-US', {minimumFractionDigits: 2})}`;
}

function submitBanglaQrPayment() {
  if (!currentScannedBanglaQr) return;
  if (!isValidBdPhone(currentScannedBanglaQr.accountNumber)) {
    showToast('সঠিক ১১-সংখ্যার বাংলা QR প্রাপক নম্বর পাওয়া যায়নি!');
    return;
  }
  const amt = parseFloat(document.getElementById('qr-pay-amount').value) || 0;
  const pin = (document.getElementById('qr-pay-pin').value || '').trim();
  const isAgent = currentScannedBanglaQr.accountType === 'AGENT';
  const fee = isAgent ? Math.round(amt * 0.01 * 100) / 100 : 0;
  const total = amt + fee;

  if (amt <= 0 || total > balance) {
    showToast('অপর্যাপ্ত ব্যালেন্স বা সঠিক পরিমাণ দিন!');
    return;
  }
  if (pin.length !== 5 || pin !== registeredPin) {
    showToast('ভুল পিন! ৫-সংখ্যার সঠিক পিন দিন');
    return;
  }

  balance -= total;
  totalExpense += total;
  const trx = '9BQ' + Math.random().toString(36).substring(2, 7).toUpperCase();
  transactions.unshift({
    id: 'tx_' + Date.now(),
    type: isAgent ? 'cashout' : 'payment',
    title: `${isAgent ? 'বাংলা QR ক্যাশ আউট' : 'বাংলা QR পেমেন্ট'} (${currentScannedBanglaQr.merchantName})`,
    trx: trx,
    time: 'আজকে',
    amount: -total,
    fee: fee
  });
  renderTransactions();
  updateBalanceDisplays();
  saveTransactionToFirebase({
    type: isAgent ? 'cashout' : 'payment',
    title: `Bangla QR (${currentScannedBanglaQr.merchantName})`,
    trx: trx,
    amount: total,
    fee: fee,
    isIncome: false
  });
  if (!isAgent && currentScannedBanglaQr.accountNumber) {
    broadcastTransactionToCloud(registeredPhone, currentScannedBanglaQr.accountNumber, amt, trx, `বাংলা QR পেমেন্ট: ${currentScannedBanglaQr.merchantName}`);
  }
  document.getElementById('qr-scan-confirm-box').style.display = 'none';
  closeModal('modal-qr');
  showToast(`🎉 বাংলা QR পেমেন্ট সফল! ৳${total} • TrxID: ${trx}`);
}

let qrCameraStream = null;
let qrScanRafId = null;

function stopBanglaQrCamera() {
  if (qrScanRafId) {
    cancelAnimationFrame(qrScanRafId);
    qrScanRafId = null;
  }
  if (qrCameraStream) {
    qrCameraStream.getTracks().forEach(t => t.stop());
    qrCameraStream = null;
  }
  const video = document.getElementById('qr-camera-video');
  const placeholder = document.getElementById('qr-camera-placeholder');
  const btn = document.getElementById('btn-qr-camera-toggle');
  if (video) {
    video.srcObject = null;
    video.style.display = 'none';
  }
  if (placeholder) placeholder.style.display = 'block';
  if (btn) btn.innerHTML = '<i class="fa-solid fa-camera"></i> ক্যামেরা চালু করুন';
}

async function toggleBanglaQrCamera() {
  if (qrCameraStream) {
    stopBanglaQrCamera();
    return;
  }
  if (!navigator.mediaDevices || !navigator.mediaDevices.getUserMedia) {
    showToast('এই ব্রাউজারে ক্যামেরা সাপোর্ট নেই—নিচের ডেমো বা QR পেস্ট ব্যবহার করুন');
    return;
  }
  try {
    qrCameraStream = await navigator.mediaDevices.getUserMedia({
      video: { facingMode: 'environment' }
    });
    const video = document.getElementById('qr-camera-video');
    const placeholder = document.getElementById('qr-camera-placeholder');
    const btn = document.getElementById('btn-qr-camera-toggle');
    video.srcObject = qrCameraStream;
    await video.play();
    video.style.display = 'block';
    if (placeholder) placeholder.style.display = 'none';
    if (btn) btn.innerHTML = '<i class="fa-solid fa-stop"></i> ক্যামেরা বন্ধ করুন';

    if ('BarcodeDetector' in window) {
      const detector = new BarcodeDetector({ formats: ['qr_code'] });
      const scanFrame = async () => {
        if (!qrCameraStream) return;
        try {
          const codes = await detector.detect(video);
          if (codes && codes.length > 0 && codes[0].rawValue) {
            document.getElementById('qr-scan-input').value = codes[0].rawValue;
            stopBanglaQrCamera();
            parseAndPreviewBanglaQr();
            showToast('বাংলা QR কোড স্ক্যান সম্পন্ন হয়েছে!');
            return;
          }
        } catch (e) {}
        qrScanRafId = requestAnimationFrame(scanFrame);
      };
      qrScanRafId = requestAnimationFrame(scanFrame);
    } else {
      showToast('ক্যামেরা চালু হয়েছে (অটো-ডিটেক্ট না থাকলে QR ছবি আপলোড বা কোড পেস্ট করুন)');
    }
  } catch (err) {
    showToast('ক্যামেরা চালু করা যায়নি — নিচে ডেমো স্ক্যান বা কোড পেস্ট ব্যবহার করুন');
  }
}

async function scanBanglaQrImageFile(input) {
  const file = input && input.files && input.files[0];
  if (!file) return;
  try {
    if (!('BarcodeDetector' in window)) {
      showToast('এই ব্রাউজারে ছবি থেকে QR স্ক্যান সাপোর্ট নেই—কোড পেস্ট করুন');
      return;
    }
    const bitmap = await createImageBitmap(file);
    const detector = new BarcodeDetector({ formats: ['qr_code'] });
    const codes = await detector.detect(bitmap);
    if (codes && codes.length > 0 && codes[0].rawValue) {
      document.getElementById('qr-scan-input').value = codes[0].rawValue;
      parseAndPreviewBanglaQr();
      showToast('ছবি থেকে বাংলা QR শনাক্ত হয়েছে!');
    } else {
      showToast('ছবিতে কোনো বৈধ QR কোড পাওয়া যায়নি');
    }
  } catch (err) {
    showToast('ছবি স্ক্যান করা যায়নি — কোড পেস্ট করে চেষ্টা করুন');
  } finally {
    input.value = '';
  }
}

function openQrModal(tab) {
  if (!isRegistered) {
    showToast('প্রথমে রেজিস্ট্রেশন সম্পন্ন করা আবশ্যক!');
    return;
  }
  openModal('modal-qr');
  renderMyBanglaQr();
  switchQrTab(tab);
}

function switchQrTab(tab) {
  const myqr = document.getElementById('qr-tab-myqr');
  const scan = document.getElementById('qr-tab-scan');
  const b1 = document.getElementById('btn-tab-myqr');
  const b2 = document.getElementById('btn-tab-scan');

  if (tab === 'myqr') {
    stopBanglaQrCamera();
    myqr.style.display = 'block';
    scan.style.display = 'none';
    b1.className = 'btn-primary';
    b2.className = 'btn-secondary';
  } else {
    myqr.style.display = 'none';
    scan.style.display = 'block';
    b1.className = 'btn-secondary';
    b2.className = 'btn-primary';
  }
}

function saveCurrentAccountToVault() {
  if (!isRegistered || !registeredPhone) return;
  const cleanMe = cleanBdPhone(registeredPhone);
  if (!cleanMe) return;
  try {
    const vault = JSON.parse(localStorage.getItem('my_cash_accounts_vault') || '{}');
    vault[cleanMe] = {
      phone: cleanMe,
      name: registeredName,
      pin: registeredPin,
      occ: registeredOccupation,
      nom: registeredNominee,
      balance: balance,
      totalIncome: totalIncome,
      totalExpense: totalExpense,
      transactions: transactions,
      incomingRequests: incomingRequests
    };
    localStorage.setItem('my_cash_accounts_vault', JSON.stringify(vault));
  } catch (e) {}
}

function renderSavedAccountsSwitcher() {
  const box = document.getElementById('prof-saved-accounts-list');
  if (!box) return;
  let vault = {};
  try { vault = JSON.parse(localStorage.getItem('my_cash_accounts_vault') || '{}'); } catch (e) {}
  const keys = Object.keys(vault);
  const currentClean = cleanBdPhone(registeredPhone);
  if (keys.length === 0) {
    box.innerHTML = '<span style="font-size: 11px; color: var(--text-secondary);">+ নতুন বাটনে ক্লিক করে আরেকটি নম্বর যোগ করুন</span>';
    return;
  }
  box.innerHTML = keys.map(k => {
    const acc = vault[k];
    const isCurrent = k === currentClean;
    return `<button type="button" onclick="switchSavedAccount('${k}')" style="border: 1.5px solid ${isCurrent ? 'var(--primary)' : 'var(--card-border)'}; background: ${isCurrent ? 'var(--primary)' : 'var(--surface)'}; color: ${isCurrent ? 'white' : 'var(--text-primary)'}; border-radius: 10px; padding: 6px 10px; font-size: 11px; font-weight: 700; cursor: pointer;">${acc.name || k} (${k})</button>`;
  }).join('');
}

function switchSavedAccount(targetPhone) {
  saveCurrentAccountToVault();
  let vault = {};
  try { vault = JSON.parse(localStorage.getItem('my_cash_accounts_vault') || '{}'); } catch (e) {}
  const acc = vault[targetPhone];
  if (!acc) return;

  isRegistered = true;
  registeredPhone = acc.phone;
  registeredName = acc.name || 'Abidur Rahman';
  registeredPin = acc.pin || '12345';
  registeredOccupation = acc.occ || 'ছাত্র / ছাত্রী';
  registeredNominee = acc.nom || 'মা (রেহানা পারভীন)';
  balance = typeof acc.balance === 'number' ? acc.balance : 25000;
  totalIncome = typeof acc.totalIncome === 'number' ? acc.totalIncome : balance;
  totalExpense = typeof acc.totalExpense === 'number' ? acc.totalExpense : 0;
  transactions = Array.isArray(acc.transactions) ? acc.transactions : [];
  incomingRequests = Array.isArray(acc.incomingRequests) ? acc.incomingRequests : [];

  localStorage.setItem('my_cash_registered', 'true');
  localStorage.setItem('my_cash_phone', registeredPhone);
  localStorage.setItem('my_cash_name', registeredName);
  localStorage.setItem('my_cash_pin', registeredPin);
  localStorage.setItem('my_cash_occ', registeredOccupation);
  localStorage.setItem('my_cash_nom', registeredNominee);
  localStorage.setItem('my_cash_balance', balance.toString());
  localStorage.setItem('my_cash_income', totalIncome.toString());
  localStorage.setItem('my_cash_expense', totalExpense.toString());
  localStorage.setItem('my_cash_transactions', JSON.stringify(transactions));
  localStorage.setItem('my_cash_requests', JSON.stringify(incomingRequests));

  document.getElementById('user-display-phone').textContent = `+88 ${registeredPhone}`;
  document.getElementById('home-name').textContent = registeredName;
  const hpSub = document.getElementById('home-phone-sub');
  if (hpSub) hpSub.textContent = registeredPhone;
  document.getElementById('home-avatar').textContent = registeredName[0].toUpperCase();
  document.getElementById('prof-name').textContent = registeredName;
  document.getElementById('prof-phone').textContent = `+88 ${registeredPhone}`;
  document.getElementById('prof-avatar').textContent = registeredName[0].toUpperCase();
  document.getElementById('prof-occ').textContent = registeredOccupation;
  document.getElementById('prof-nom').textContent = registeredNominee;
  document.getElementById('qr-user-name').textContent = registeredName;
  document.getElementById('qr-user-phone').textContent = `+88 ${registeredPhone}`;
  document.getElementById('acc-main-phone').textContent = `+88 ${registeredPhone} • সক্রিয়`;

  if (typeof bindFirebaseLiveSync === 'function' && firebaseDb) {
    bindFirebaseLiveSync(registeredPhone, false);
  }
  closeModal('modal-profile');
  goToHome();
  showToast(`✓ অ্যাকাউন্ট পরিবর্তন: ${registeredName} (${registeredPhone})`);
}

function startAdditionalAccountReg() {
  saveCurrentAccountToVault();
  closeModal('modal-profile');
  resetAppForDemo();
}

function forceCloudSyncNow() {
  syncLocalMailboxRequests();
  if (typeof window._activeFbSyncNow === 'function') {
    window._activeFbSyncNow(true);
  } else {
    showToast('লোকাল সিঙ্ক সম্পন্ন হয়েছে ✓');
  }
}

initApp();
initFirebase();
