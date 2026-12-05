<?php

function load_data($file_name) {
	if (!file_exists($file_name)) {
		return false;
	}

	$json_data = file_get_contents($file_name);

	return json_decode($json_data, true);
}

function scoredump($input, $qna) {
	for ($i = 0; $i < count($qna); $i++) {
		similar_text($input, $qna[$i]["input"], $simscore);
		echo $input . " <> " . $qna[$i]["input"] . "\t" . $simscore . "\n";
	}
}

function normalize($input) {
	$clean = trim(strtolower($input));
	$clean = preg_replace("/\s+/", "", $clean);
	$clean = str_replace(['.', ',', '?', '!'], '', $clean);
	return $clean;
}

/**
 * Memecah teks menjadi token kata bermakna (tanpa stopword umum)
 * untuk membantu pencocokan topik proyek dan menolak pertanyaan di luar konteks.
 */
function tokenize_meaningful($text) {
	$clean = strtolower(trim($text));
	$clean = str_replace(['mq-135', 'esp32-s3', 'fail-safe', 'wi-fi', 'ssd-1306'], ['mq135', 'esp32s3', 'failsafe', 'wifi', 'ssd1306'], $clean);
	$clean = preg_replace('/[^a-z0-9]+/', ' ', $clean);
	$parts = preg_split('/\s+/', trim($clean));

	$stopwords = [
		'apa', 'apakah', 'apaan', 'yang', 'di', 'ke', 'dari', 'dan', 'atau',
		'ini', 'itu', 'saja', 'aja', 'bagaimana', 'gimana', 'berapa', 'siapa',
		'kenapa', 'mengapa', 'kapan', 'mana', 'kamu', 'aku', 'saya', 'kita',
		'kami', 'mereka', 'dia', 'nya', 'ya', 'yah', 'ga', 'gak', 'nggak',
		'tidak', 'tak', 'bisa', 'dapat', 'ada', 'adalah', 'merupakan', 'untuk',
		'buat', 'dengan', 'pada', 'dalam', 'jika', 'kalau', 'kalo', 'bila',
		'saat', 'ketika', 'sudah', 'udah', 'belum', 'lagi', 'masih', 'mau',
		'ingin', 'dong', 'sih', 'nih', 'deh', 'kok', 'lah', 'pun', 'juga',
		'hanya', 'cuma', 'tentang', 'seputar', 'soal', 'tolong', 'coba',
		'jelaskan', 'kasih', 'tahu', 'tau', 'pakai', 'pake', 'dipakai',
		'digunakan', 'gunakan', 'cara', 'kerja', 'bekerja', 'butuh', 'perlu',
		'terjadi', 'direncanakan', 'fungsi', 'alat', 'sistem'
	];

	$tokens = [];
	foreach ($parts as $word) {
		if ($word === '' || strlen($word) < 2) {
			continue;
		}
		if (in_array($word, $stopwords, true)) {
			continue;
		}
		$tokens[] = $word;
	}

	return array_values(array_unique($tokens));
}

function get_out_of_context_response() {
	$fallbacks = [
		"Maaf, aku Echo Bot—asisten yang dilatih khusus untuk menjawab pertanyaan seputar sistem otomasi fail-safe kualitas udara dan pencahayaan adaptif berbasis ESP32-S3. Silakan tanyakan soal sensor, mekanisme fail-safe, pin GPIO, atau integrasi dashboard-nya, ya!",
		"Mohon maaf, pertanyaan tersebut di luar topik yang aku pahami. Aku hanya dilatih untuk membantu seputar sistem Echo Bot (sensor MQ-135, LDR, DHT11, fail-safe, aktuator, dan dashboard Firebase).",
		"Wah, itu di luar topik pengetahuanku! Aku adalah asisten AI khusus sistem pintar ESP32-S3 Echo Bot. Coba tanyakan tentang cara kerja fail-safe, pemetaan pin, atau komponen alatnya, ya."
	];

	return $fallbacks[random_int(0, count($fallbacks) - 1)];
}

function get_response($input, $qna) {
	$normalizedInput = normalize($input);
	if ($normalizedInput === '') {
		return get_out_of_context_response();
	}

	$inputTokens = tokenize_meaningful($input);
	$idxmax = -1;
	$scoremax = 0.0;

	for ($i = 0; $i < count($qna); $i++) {
		$pattern = isset($qna[$i]["input"]) ? $qna[$i]["input"] : "";
		$normalizedPattern = normalize($pattern);
		similar_text($normalizedInput, $normalizedPattern, $simscore);

		$patternTokens = tokenize_meaningful($pattern);
		$matchedCount = 0;
		foreach ($inputTokens as $inTok) {
			foreach ($patternTokens as $patTok) {
				if ($inTok === $patTok || (strlen($inTok) >= 4 && strlen($patTok) >= 4 && (str_contains($patTok, $inTok) || str_contains($inTok, $patTok)))) {
					$matchedCount++;
					break;
				}
			}
		}

		$score = 0.0;
		if ($simscore >= 72.0) {
			$score = $simscore + ($matchedCount * 5.0);
		} elseif ($matchedCount > 0 && count($inputTokens) > 0) {
			$coverageIn = $matchedCount / count($inputTokens);
			$coveragePat = $matchedCount / max(count($patternTokens), 1);
			// Pastikan kecocokan kata kunci cukup relevan terhadap pertanyaan user
			if ($coverageIn >= 0.4 || $matchedCount >= 2) {
				$score = 60.0 + ($coverageIn * 25.0) + ($coveragePat * 10.0) + ($simscore * 0.1);
			}
		}

		if ($score > $scoremax) {
			$idxmax = $i;
			$scoremax = $score;
		}
	}

	if ($idxmax < 0 || $scoremax < 60.0) {
		return get_out_of_context_response();
	}

	$responses = $qna[$idxmax]["response"];
	$selidxresp = random_int(0, count($responses) - 1);

	return $responses[$selidxresp];
}
