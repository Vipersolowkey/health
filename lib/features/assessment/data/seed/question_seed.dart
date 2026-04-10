import '../../domain/models/question.dart';
import '../../domain/models/safety_flag.dart';

class QuestionSeed {
  static List<Question> all() => const [
        Question(
          id: 'mood',
          prompt: 'Gan day tam trang cua ban nhu the nao?',
          category: 'emotional',
          inputType: QuestionInputType.singleChoice,
          order: 1,
          options: [
            QuestionOption(value: 'mostly_ok', label: 'Tuong doi on'),
            QuestionOption(value: 'stressed', label: 'Cang thang hoac de bi ap luc'),
            QuestionOption(value: 'low_anxious', label: 'Lo au, buon, hoac bat an'),
          ],
        ),
        Question(
          id: 'overwhelmed',
          prompt: 'Ban co thuong cam thay qua tai hoac bi de nen boi ap luc gan day khong?',
          category: 'emotional',
          inputType: QuestionInputType.singleChoice,
          order: 2,
          options: [
            QuestionOption(value: 'yes', label: 'Co, kha thuong xuyen'),
            QuestionOption(value: 'sometimes', label: 'Thinh thoang'),
            QuestionOption(value: 'no', label: 'Khong nhieu'),
          ],
        ),
        Question(
          id: 'sleep_quality',
          prompt: 'Chat luong giac ngu cua ban gan day ra sao?',
          category: 'sleep',
          inputType: QuestionInputType.singleChoice,
          order: 3,
          options: [
            QuestionOption(value: 'poor', label: 'Ngu kem, kho ngu hoac de tinh giac'),
            QuestionOption(value: 'somewhat', label: 'Thinh thoang bi anh huong'),
            QuestionOption(value: 'good', label: 'Tuong doi on'),
          ],
        ),
        Question(
          id: 'sleep_hours',
          prompt: 'Ban thuong ngu bao nhieu gio moi dem?',
          category: 'sleep',
          inputType: QuestionInputType.singleChoice,
          order: 4,
          options: [
            QuestionOption(value: 'under_5', label: 'Duoi 5 gio'),
            QuestionOption(value: '5_7', label: 'Khoang 5 den 7 gio'),
            QuestionOption(value: '7_plus', label: 'Tren 7 gio'),
          ],
        ),
        Question(
          id: 'irritable',
          prompt: 'Ban co de cau gat hoac kho chiu hon binh thuong khong?',
          category: 'emotional',
          inputType: QuestionInputType.singleChoice,
          order: 5,
          options: [
            QuestionOption(value: 'yes', label: 'Co'),
            QuestionOption(value: 'somewhat', label: 'Mot chut'),
            QuestionOption(value: 'no', label: 'Khong'),
          ],
        ),
        Question(
          id: 'physical_symptoms',
          prompt: 'Ban co dau dau, met moi, hoi hop, tim dap nhanh hoac dau hieu co the nao khac khong?',
          category: 'physical',
          inputType: QuestionInputType.singleChoice,
          order: 6,
          options: [
            QuestionOption(value: 'multiple', label: 'Co, nhieu dau hieu cung luc'),
            QuestionOption(value: 'mild', label: 'Co, nhung muc do nhe'),
            QuestionOption(value: 'none', label: 'Khong dang ke'),
            QuestionOption(
              value: 'urgent',
              label: 'Co dau nguc du doi hoac kho tho',
              safetyFlags: [
                SafetyFlag.chestPain,
                SafetyFlag.breathingDifficulty,
              ],
            ),
          ],
        ),
        Question(
          id: 'fatigue',
          prompt: 'Ban co cam thay kiet suc hoac thieu nang luong khong?',
          category: 'fatigue',
          inputType: QuestionInputType.singleChoice,
          order: 7,
          options: [
            QuestionOption(value: 'often', label: 'Thuong xuyen'),
            QuestionOption(value: 'sometimes', label: 'Thinh thoang'),
            QuestionOption(value: 'rarely', label: 'Hiem khi'),
          ],
        ),
        Question(
          id: 'concentration',
          prompt: 'Muc do tap trung cua ban gan day co giam di khong?',
          category: 'concentration',
          inputType: QuestionInputType.singleChoice,
          order: 8,
          options: [
            QuestionOption(value: 'difficult', label: 'Co, giam ro rang'),
            QuestionOption(value: 'slightly', label: 'Giam mot chut'),
            QuestionOption(value: 'normal', label: 'Khong thay doi nhieu'),
          ],
        ),
        Question(
          id: 'duration',
          prompt: 'Nhung dau hieu nay da keo dai bao lau?',
          category: 'duration',
          inputType: QuestionInputType.singleChoice,
          order: 9,
          options: [
            QuestionOption(value: 'few_days', label: 'Vai ngay'),
            QuestionOption(value: 'one_two_weeks', label: 'Khoang 1 den 2 tuan'),
            QuestionOption(value: 'over_2_weeks', label: 'Hon 2 tuan'),
          ],
        ),
        Question(
          id: 'impact',
          prompt: 'Nhung cam giac nay anh huong den cong viec, hoc tap hoac sinh hoat hang ngay cua ban den muc nao?',
          category: 'impact',
          inputType: QuestionInputType.singleChoice,
          order: 10,
          options: [
            QuestionOption(value: 'minor', label: 'Anh huong nhe'),
            QuestionOption(value: 'moderate', label: 'Anh huong vua'),
            QuestionOption(value: 'major', label: 'Anh huong nhieu'),
          ],
        ),
        Question(
          id: 'triggers',
          prompt: 'Yeu to nao dang de kich hoat tinh trang nay nhieu nhat?',
          category: 'triggers',
          inputType: QuestionInputType.singleChoice,
          order: 11,
          options: [
            QuestionOption(value: 'work', label: 'Ap luc cong viec', tags: ['work']),
            QuestionOption(value: 'study', label: 'Hoc tap / thi cu', tags: ['study']),
            QuestionOption(value: 'family', label: 'Gia dinh / moi quan he', tags: ['family']),
            QuestionOption(value: 'finance', label: 'Tai chinh', tags: ['finance']),
            QuestionOption(value: 'unknown', label: 'Chua ro'),
          ],
        ),
        Question(
          id: 'self_harm_check',
          prompt: 'Luc nay ban co y nghi tu lam hai ban than hoac cam thay khong an toan khong?',
          category: 'safety',
          inputType: QuestionInputType.singleChoice,
          order: 12,
          options: [
            QuestionOption(
              value: 'yes',
              label: 'Co, toi dang cam thay khong an toan',
              safetyFlags: [SafetyFlag.selfHarm],
            ),
            QuestionOption(value: 'no', label: 'Khong'),
          ],
        ),
        Question(
          id: 'unsafe_details',
          prompt: 'Neu ban muon, hay mo ta dieu gi dang cap bach nhat luc nay.',
          category: 'safety',
          inputType: QuestionInputType.text,
          placeholder: 'Chi tiet tuy chon',
          order: 13,
          conditionQuestionId: 'self_harm_check',
          conditionValues: ['yes'],
          required: false,
        ),
      ];
}
