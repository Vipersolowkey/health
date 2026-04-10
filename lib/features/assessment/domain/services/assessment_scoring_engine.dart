import '../models/assessment_answer.dart';
import '../models/assessment_result.dart';
import '../models/recommendation.dart';
import '../models/risk_level.dart';
import '../models/safety_flag.dart';

class AssessmentScoringEngine {
  AssessmentResult evaluate({
    required Map<String, AssessmentAnswer> answers,
    required List<SafetyFlag> safetyFlags,
  }) {
    if (safetyFlags.isNotEmpty) {
      return AssessmentResult(
        riskLevel: RiskLevel.urgent,
        summary:
            'Cau tra loi cua ban co the bao gom dau hieu nguy cap, vi vay he thong se uu tien huong dan an toan thay vi tong hop stress thong thuong.',
        why: const [
          'He thong phat hien noi dung co the lien quan den tinh huong khan cap hoac nguy co cao.',
          'Trong truong hop nay, ung dung khong nen tiep tuc dua ra tong hop stress thong thuong.',
        ],
        detectedFactors: safetyFlags.map(_safetyLabel).toList(),
        recommendations: const [
          Recommendation(
            title: 'Tim ho tro khan cap ngay',
            description:
                'Lien he cap cuu dia phuong hoac den co so y te gan nhat neu trieu chung dang nghiem trong.',
            isUrgent: true,
          ),
          Recommendation(
            title: 'Bao cho mot nguoi dang tin cay',
            description:
                'Hay cho nguoi than, ban be hoac dong nghiep biet tinh trang cua ban de ban khong phai xu ly mot minh.',
            isUrgent: true,
          ),
        ],
        followUpSuggested: true,
        safetyFlags: safetyFlags,
      );
    }

    final score = _computeScore(answers);
    final riskLevel = score >= 7
        ? RiskLevel.high
        : score >= 4
            ? RiskLevel.medium
            : RiskLevel.low;

    final factors = _detectFactors(answers);
    final why = _generateWhy(answers, riskLevel);

    return AssessmentResult(
      riskLevel: riskLevel,
      summary: _summaryFor(riskLevel),
      why: why,
      detectedFactors: factors,
      recommendations: _recommendationsFor(riskLevel),
      followUpSuggested: riskLevel != RiskLevel.low,
      safetyFlags: const [],
    );
  }

  int _computeScore(Map<String, AssessmentAnswer> answers) {
    var score = 0;
    final values = answers.map((key, value) => MapEntry(key, value.value));

    if (values['sleep_quality'] == 'poor' || values['sleep_hours'] == 'under_5') {
      score += 2;
    }
    if (values['fatigue'] == 'often') {
      score += 1;
    }
    if (values['overwhelmed'] == 'yes') {
      score += 2;
    }
    if (values['irritable'] == 'yes') {
      score += 1;
    }
    if (values['impact'] == 'major') {
      score += 2;
    }
    if (values['impact'] == 'moderate') {
      score += 1;
    }
    if (values['duration'] == 'over_2_weeks') {
      score += 2;
    }
    if (values['physical_symptoms'] == 'multiple') {
      score += 2;
    }
    if (values['concentration'] == 'difficult') {
      score += 1;
    }
    if (values['mood'] == 'low_anxious') {
      score += 1;
    }

    return score;
  }

  List<String> _detectFactors(Map<String, AssessmentAnswer> answers) {
    final factors = <String>[];
    final optionLabels = answers.values.map((e) => e.label.toLowerCase()).toList();

    if (answers['sleep_quality']?.value == 'poor' ||
        answers['sleep_hours']?.value == 'under_5') {
      factors.add('Giac ngu dang bi anh huong hoac thieu ngu');
    }
    if (answers['impact']?.value == 'major') {
      factors.add('Tinh trang dang anh huong ro den cong viec, hoc tap hoac sinh hoat');
    }
    if (answers['duration']?.value == 'over_2_weeks') {
      factors.add('Cac dau hieu da keo dai hon 2 tuan');
    }
    if (optionLabels.any((text) => text.contains('cong viec'))) {
      factors.add('Ap luc cong viec la mot yeu to kich hoat chinh');
    }
    if (optionLabels.any((text) => text.contains('gia dinh'))) {
      factors.add('Ap luc tu gia dinh hoac moi quan he');
    }
    if (optionLabels.any((text) => text.contains('tai chinh'))) {
      factors.add('Gan nang tai chinh co the dang dong gop vao muc do cang thang');
    }
    if (answers['physical_symptoms']?.value == 'multiple') {
      factors.add('Co nhieu dau hieu the chat thuong di kem stress');
    }

    return factors.isEmpty ? ['Da ghi nhan mot so dau hieu stress muc do nhe'] : factors;
  }

  List<String> _generateWhy(
    Map<String, AssessmentAnswer> answers,
    RiskLevel level,
  ) {
    final why = <String>[];

    if (answers['sleep_quality']?.value == 'poor') {
      why.add('Ban cho biet giac ngu dang bi anh huong, va dieu nay thuong lam tang gan nang stress.');
    }
    if (answers['fatigue']?.value == 'often') {
      why.add('Cam giac met moi thuong xuyen cho thay co the va tinh than cua ban dang kho hoi phuc.');
    }
    if (answers['impact']?.value == 'major') {
      why.add('Ban danh gia tinh trang nay dang anh huong nhieu den cong viec, hoc tap hoac sinh hoat hang ngay.');
    }
    if (answers['duration']?.value == 'over_2_weeks') {
      why.add('Cac dau hieu da keo dai hon 2 tuan, nen phan check-in nay uu tien muc theo doi cao hon.');
    }
    if (answers['irritable']?.value == 'yes') {
      why.add('De cau gat hoac kho chiu hon binh thuong co the la dau hieu cua cang thang keo dai.');
    }

    if (why.isEmpty) {
      why.add(
        level == RiskLevel.low
            ? 'Mau cau tra loi hien tai nghieng ve dau hieu stress muc do nhe va thoi gian xuat hien chua dai.'
            : 'Tong hop cau tra loi cho thay ban dang co mot muc tai stress dang ke can tiep tuc theo doi.',
      );
    }

    return why;
  }

  String _summaryFor(RiskLevel level) {
    return switch (level) {
      RiskLevel.low =>
        'Ket qua sang loc hien tai cho thay cac dau hieu co the lien quan den stress o muc thap. Ban nen tiep tuc nghi ngo, quan sat giac ngu va theo doi trieu chung trong vai ngay toi.',
      RiskLevel.medium =>
        'Ket qua sang loc cho thay dau hieu stress muc do vua. Mot so van de dang bat dau anh huong den suc khoe tinh than hoac the chat cua ban va nen duoc theo doi chu dong.',
      RiskLevel.high =>
        'Ket qua sang loc cho thay gan nang stress o muc cao va co kha nang dang anh huong den kha nang van hanh hang ngay. Ban nen can nhac tim ho tro chuyen mon som.',
      RiskLevel.urgent => 'Can uu tien xu ly khan cap.',
    };
  }

  List<Recommendation> _recommendationsFor(RiskLevel level) {
    return switch (level) {
      RiskLevel.low => const [
          Recommendation(
            title: 'Duy tri check-in ngan moi ngay',
            description:
                'Theo doi giac ngu, tam trang va yeu to kich hoat trong 5 den 7 ngay de xem xuan huong co cai thien hay khong.',
            isUrgent: false,
          ),
          Recommendation(
            title: 'Bo sung khoang nghi phuc hoi nho',
            description:
                'Thu giam thoi gian man hinh buoi toi, uong du nuoc, van dong nhe va giu gio ngu on dinh.',
            isUrgent: false,
          ),
        ],
      RiskLevel.medium => const [
          Recommendation(
            title: 'Chu dong giam bot mot nguon ap luc',
            description:
                'Neu co the, hay uu tien lai cong viec / hoc tap va cat giam mot dau viec khong thiet yeu trong tuan nay.',
            isUrgent: false,
          ),
          Recommendation(
            title: 'Can nhac trao doi voi chuyen gia neu trieu chung keo dai',
            description:
                'Neu tinh trang khong giam hoac tiep tuc nang hon, ban co the tim den bac si hoac chuyen gia suc khoe tam than duoc cap phep.',
            isUrgent: false,
          ),
        ],
      RiskLevel.high => const [
          Recommendation(
            title: 'Sap xep ho tro chuyen mon som',
            description:
                'Hay can nhac dat lich voi bac si, nha tam ly hoac chuyen gia suc khoe tam than de duoc danh gia ky hon.',
            isUrgent: false,
          ),
          Recommendation(
            title: 'Thong bao cho mot nguoi co the dong hanh',
            description:
                'Chia se voi mot nguoi dang tin cay de ban co them ho tro ben ngoai ung dung.',
            isUrgent: false,
          ),
        ],
      RiskLevel.urgent => const [],
    };
  }

  String _safetyLabel(SafetyFlag flag) {
    return switch (flag) {
      SafetyFlag.selfHarm => 'Noi dung lien quan den nguy co tu lam hai ban than',
      SafetyFlag.chestPain => 'Co dau hieu dau nguc nghiem trong',
      SafetyFlag.breathingDifficulty => 'Co dau hieu kho tho nghiem trong',
      SafetyFlag.fainting => 'Co dau hieu ngat / mat y thuc',
      SafetyFlag.strokeLikeSymptoms => 'Co dau hieu giong dot quy',
      SafetyFlag.allergicReaction => 'Co dau hieu phan ung di ung nghiem trong',
    };
  }
}
