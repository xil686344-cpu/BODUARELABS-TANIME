# TANIME — consegne per la prossima IA

Costruisci un'app desktop per creare sottotitoli tradotti da video locali.

## Requisiti principali

- L'utente seleziona un video locale e una lingua di destinazione.
- Rilevare automaticamente la lingua parlata, permettendo la selezione manuale
  quando il rilevamento è errato.
- Trascrivere il parlato in segmenti con timestamp.
- Tradurre i segmenti senza perdere o alterare la sincronizzazione originale.
- Consentire revisione e modifica di testo e tempi prima dell'esportazione.
- Esportare un file SRT e un video con sottotitoli hardcoded.
- Conservare l'audio originale nel video esportato.
- Voci sovrapposte (flashback, scene affollate, brusio da una sola fonte):
  separare protagonista in alto e fondo in basso; i ruoli automatici vanno
  sempre rivisti a mano prima dell'export.
- Prima piattaforma: macOS Intel.
- Preferire modelli e trattamento locali; non caricare media o trascrizioni
  su servizi remoti.
- Mostrare chiaramente progressi, errori, lingua rilevata e modelli mancanti.

## Funzioni utili per appassionati di anime

- Glossario modificabile per nomi di personaggi, luoghi e termini ricorrenti.
- Opzione per preservare honorifics e nomi propri.
- Controlli per font, dimensione, colore, bordo e posizione dei sottotitoli.
- Gestione di righe lunghe e segmenti brevi.
- Anteprima con possibilità di correggere la traduzione e il timestamp.
- Più avanti: sottotitoli bilingui e traduzione coerente tra episodi.
- Diarizzazione reale (es. whisperx/pyannote) quando modelli e licenze lo
  permettono; finché manca, euristica di continuità + revisione manuale.

## Priorità di implementazione

1. Verificare che pipeline, SRT e test siano corretti.
2. Implementare adapter FFmpeg per estrazione audio e rendering.
3. Scegliere ASR e traduzione compatibili con macOS Intel e uso offline.
4. Verificare lingue supportate, licenze, RAM, dimensioni e velocità reali.
5. Collegare un flusso completo su un breve video di test autorizzato.
6. Costruire UI PySide6 con progressi, annullamento e revisione.
7. Testare file con audio rumoroso, musica, silenzi e dialoghi sovrapposti.
8. Provare l'intero flusso con la rete disabilitata.

Non dichiarare il prodotto funzionante finché i motori reali non sono collegati
e provati. Non inventare traduzioni in caso di modello mancante o errore.
