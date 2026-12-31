import SwiftData
import SwiftUI

struct ParentSettingsView: View {

    @State private var viewModel = ViewModel()
    @State private var showLevels = false
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var context
    @ObservedObject private var avatarStore = AvatarStore.shared
    @AppStorage("avatarCharacter") private var character: AvatarCharacter = .boy

    /// الشخصية حسب الجنس المختار
    private var selectedCharacter: AvatarCharacter {
        viewModel.gender == "بنت" ? .girl : .boy
    }

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                header

                HStack(alignment: .top, spacing: 24) {
                    rightColumn
                    leftColumn
                }
            }
            .padding(.horizontal, 26)
            .padding(.bottom, 26)
            .padding(.top, -8)   // كل ما صغّرت الرقم ارتفعت الأزرار
        }
        .toolbar(.hidden, for: .navigationBar)   // يشيل مكان بار النظام
        .background(Color("BackgroundColor"))
        .foregroundStyle(Color.text)
        .font(.title3)
        .environment(\.layoutDirection, .rightToLeft)
        .sheet(isPresented: $viewModel.showName) {
            PlayerProfileView(name: $viewModel.name,
                              gender: $viewModel.gender,
                              genders: viewModel.genders)
        }
        .sheet(isPresented: $showLevels) {
            LearningLevelCard()
                .environment(\.layoutDirection, .rightToLeft)
                .presentationSizing(.page)   // يكبّر النافذة
        }
        .onChange(of: viewModel.balance) { viewModel.saveWalletSettings() }
        .onChange(of: viewModel.childCanEdit) { viewModel.saveWalletSettings() }
        .alert("نبدأ من جديد؟", isPresented: $viewModel.showReset) {
            Button("نعم، نبدأ من جديد", role: .destructive) {
                viewModel.reset()
                viewModel.resetGames(context: context)
                avatarStore.remove()
                character = selectedCharacter
            }
            Button("إلغاء", role: .cancel) { }
        } message: {
            Text("سيتم إعادة تعيين مستوى طفلك وجميع الإعدادات.")
        }
    }

    private var header: some View {
        ZStack {
            Text("الإعدادات")
                .font(.largeTitle.bold())

            HStack {
                Button {
                    dismiss()
                } label: {
                    Label("رجوع", systemImage: "chevron.backward")
                        .foregroundStyle(Color.button)
                        .padding(.horizontal, 32)
                        .frame(height: 52)
                        .background {
                            Capsule()
                                .fill(Color.card)
                                .shadow(color: Color.lightLilac, radius: 0, y: 5)
                        }
                }

                Spacer()

                Button {
                    viewModel.save()
                    character = selectedCharacter
                    dismiss()
                } label: {
                    Label("حفظ", systemImage: "checkmark")
                        .foregroundStyle(.white)
                        .padding(.horizontal, 32)
                        .frame(height: 52)
                        .background(Color.button, in: Capsule())
                }
            }
        }
    }

    private var rightColumn: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("اللاعب")
                .foregroundStyle(.secondary)

            playerCard

            Text("المصروف في المحفظة")
                .foregroundStyle(.secondary)
                .padding(.top)

            moneyCard
        }
        .frame(maxWidth: .infinity)
    }

    private var playerCard: some View {
        VStack(spacing: 16) {
            Button {
                viewModel.showName = true
            } label: {
                HStack(spacing: 16) {
                    AvatarView(character: selectedCharacter,
                               photo: avatarStore.photo)
                        .frame(width: 60)
                    Text("ملف اللاعب")
                    Spacer()
                    Text(viewModel.name)
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.forward")
                        .foregroundStyle(Color.button)
                }
            }

            Divider()

            // الضغط على التقدم يفتح المستويات
            Button {
                showLevels = true
            } label: {
                HStack(spacing: 16) {
                    Image(systemName: "play")
                        .foregroundStyle(Color.button)
                        .frame(width: 48, height: 48)
                        .background(Color("IconBackgroundColorIconBackgroundColor"), in: RoundedRectangle(cornerRadius: 12))
                    Text("التقدم")
                    Spacer()
                    Text(viewModel.progressText)
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.forward")
                        .foregroundStyle(Color.button)
                }
                .contentShape(Rectangle())
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 24))
    }

    private var moneyCard: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("كم ريال نحط في المحفظة؟")

            HStack(spacing: 16) {
                ForEach(viewModel.amounts, id: \.self) { value in
                    let isSelected: Bool = !viewModel.isCustomAmount && viewModel.balance == value
                    let fill: Color = isSelected ? Color.button : Color.card
                    let border: Color = isSelected ? Color.button : Color.lightLilac
                    let textColor: Color = isSelected ? Color.white : Color.text

                    Button {
                        viewModel.balance = value
                        viewModel.isCustomAmount = false
                    } label: {
                        Text(BasketTexts.number(value))
                            .foregroundStyle(textColor)
                            .frame(maxWidth: .infinity, minHeight: 64)
                            .background(fill, in: RoundedRectangle(cornerRadius: 16))
                            .overlay(RoundedRectangle(cornerRadius: 16).stroke(border, lineWidth: 3))
                    }
                }

                let isOther: Bool = viewModel.isCustomAmount || !viewModel.amounts.contains(viewModel.balance)

                Button {
                    viewModel.isCustomAmount = true
                } label: {
                    Text("مبلغ آخر")
                        .foregroundStyle(isOther ? Color.white : Color.text)
                        .frame(maxWidth: .infinity, minHeight: 64)
                        .background(isOther ? Color.button : Color.card, in: RoundedRectangle(cornerRadius: 16))
                        .overlay(RoundedRectangle(cornerRadius: 16).stroke(isOther ? Color.button : Color.lightLilac, lineWidth: 3))
                }
            }

            if viewModel.isCustomAmount {
                TextField("اكتب المبلغ", value: $viewModel.balance, format: .number.locale(viewModel.arabic))
                    .keyboardType(.numberPad)
                    .textFieldStyle(.roundedBorder)
            }

            Text("محفظة للتعلم، ليست مالاً حقيقيًا ولا توجد مدفوعات او تحويلات.")
                .font(.body)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity)
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 24))
    }

    private var leftColumn: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("المصروف والاختيار")
                .foregroundStyle(.secondary)

            questionsCard

            Text("نصائح الأهل")
                .foregroundStyle(.secondary)
                .padding(.top)

            tipsCard

            Button {
                viewModel.showReset = true
            } label: {
                Label("نبدأ من جديد", systemImage: "arrow.clockwise")
                    .foregroundStyle(Color.button)
                    .frame(maxWidth: .infinity, minHeight: 72)
                    .background(Color.card, in: RoundedRectangle(cornerRadius: 24))
                    .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.button, lineWidth: 3))
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var questionsCard: some View {
        VStack(spacing: 16) {
            Toggle(isOn: $viewModel.dailyAllowance) {
                toggleLabel(icon: "clock",
                            title: "مصروف يومي ثابت",
                            subtitle: "مبلغ منتظم يساعده على فهم الروتين اليومي")
            }

            Divider()

            Toggle(isOn: $viewModel.childCanEdit) {
                toggleLabel(icon: "slider.horizontal.3",
                            title: "تعديل المصروف بنفسه",
                            subtitle: "منحه مساحة أكبر للاختيار عندما يكون مستعداً")
            }
        }
        .tint(Color.button)
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 24))
    }

    private func toggleLabel(icon: String, title: String, subtitle: String) -> some View {
        HStack(spacing: 16) {
            Image(systemName: icon)
                .foregroundStyle(Color.button)
                .frame(width: 48, height: 48)
                .background(Color("IconBackgroundColorIconBackgroundColor"), in: RoundedRectangle(cornerRadius: 12))
            VStack(alignment: .leading, spacing: 4) {
                Text(title)
                    .bold()
                Text(subtitle)
                    .font(.body)
                    .foregroundStyle(.secondary)
            }
        }
    }

    private var tipsCard: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 12) {
                Image(systemName: "heart")
                    .foregroundStyle(Color.button)
                    .frame(width: 48, height: 48)
                    .background(Color("IconBackgroundColorIconBackgroundColor"), in: Circle())
                Text("دعمكم يصنع الفرق")
                    .bold()
            }

            Text("شجّعوه على المحاولة، وافرحوا بكل خطوة ولو كانت صغيرة، فكل طفل يتعلّم بطريقته وعلى مهله.")
                .font(.body)
                .foregroundStyle(.secondary)

            Text("والتطبيق لحاله ما يكفي: طبّقوا المهمة معه في المتجر، فهناك يصير التعلّم حقيقي ويثبت.")
                .font(.body)
                .foregroundStyle(.secondary)

            Text("نختار معه، لا بدلاً عنه.")
                .bold()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 24)
        .padding(.vertical, 18)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 24))
    }
}

struct LearningLevelCard: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("learningLevel") private var level = 1

    private let skills: [(icon: String, title: String)] = [
        ("number", "العدّ"),
        ("arrow.up.arrow.down", "معرفة الأقل والأكبر"),
        ("banknote", "معرفة النقود وفئاتها"),
        ("tag", "أسعار المنتجات"),
        ("creditcard", "طريقة الدفع (مفاهيم مبسّطة)")
    ]

    var body: some View {
        ScrollView {
            VStack(spacing: 16) {
                Text("مستوى اللاعب")
                    .font(.title.bold())
                    .padding(.bottom, 8)

                beginnerCard
                lockedCard("المستوى ٢: المتوسط")
                lockedCard("المستوى ٣: المتقدم")

                Button {
                    level = 1
                    dismiss()
                } label: {
                    Text("تم")
                        .bold()
                        .foregroundStyle(.white)
                        .frame(maxWidth: .infinity, minHeight: 56)
                        .background(Color.button, in: Capsule())
                }
                .padding(.top, 8)
            }
            .padding(28)
        }
        .background(Color("BackgroundColor"))
        .foregroundStyle(Color.text)
    }

    private var beginnerCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack {
                Text("المستوى ١: المبتدئ")
                    .font(.title3.bold())
                Spacer()
                Image(systemName: "checkmark.circle.fill")
                    .font(.title2)
                    .foregroundStyle(Color.button)
            }

            Divider()

            ForEach(skills, id: \.title) { skill in
                HStack(spacing: 12) {
                    Image(systemName: skill.icon)
                        .foregroundStyle(Color.button)
                        .frame(width: 36, height: 36)
                        .background(Color("IconBackgroundColorIconBackgroundColor"), in: RoundedRectangle(cornerRadius: 10))
                    Text(skill.title)
                        .font(.body)
                }
            }
        }
        .padding(20)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 24))
        .overlay(RoundedRectangle(cornerRadius: 24).stroke(Color.button, lineWidth: 3))
    }

    private func lockedCard(_ title: String) -> some View {
        HStack(spacing: 12) {
            Image(systemName: "lock")
            Text(title)
            Spacer()
            Text("قريباً")
                .font(.callout)
                .padding(.horizontal, 14)
                .padding(.vertical, 6)
                .background(Color.lightLilac, in: Capsule())
        }
        .foregroundStyle(.secondary)
        .padding(20)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 24))
    }
}

#Preview(traits: .landscapeLeft) {
    ParentSettingsView()
}

