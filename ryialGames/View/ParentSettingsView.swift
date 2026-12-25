import SwiftUI

struct ParentSettingsView: View {

    @State private var viewModel = ViewModel()
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 32) {
                header

                HStack(alignment: .top, spacing: 32) {
                    rightColumn
                    leftColumn
                }
            }
            .padding(32)
        }
        .background(Color("BackgroundColor"))
        .foregroundStyle(Color.text)
        .font(.title3)
        .environment(\.layoutDirection, .rightToLeft)
        .alert("الاسم", isPresented: $viewModel.showName) {
            TextField("الاسم", text: $viewModel.name)
            Button("تم") { }
        }
        .alert("نبدأ من جديد؟", isPresented: $viewModel.showReset) {
            Button("نعم، نبدأ من جديد", role: .destructive) {
                viewModel.reset()
            }
            Button("إلغاء", role: .cancel) { }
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
                        .padding(.horizontal, 36)
                        .frame(height: 68)
                        .background {
                            Capsule()
                                .fill(Color.card)
                                .shadow(color: Color.lightLilac, radius: 0, y: 5)
                        }
                }

                Spacer()

                Button {
                    viewModel.save()
                    dismiss()
                } label: {
                    Label("حفظ", systemImage: "checkmark")
                        .foregroundStyle(.white)
                        .padding(.horizontal, 36)
                        .frame(height: 68)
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
                    Image(systemName: "person")
                        .foregroundStyle(Color.button)
                        .frame(width: 56, height: 56)
                        .background(Color("IconBackgroundColorIconBackgroundColor"), in: RoundedRectangle(cornerRadius: 14))
                    Text("الاسم")
                    Spacer()
                    Text(viewModel.name)
                        .foregroundStyle(.secondary)
                    Image(systemName: "chevron.forward")
                        .foregroundStyle(Color.button)
                }
            }

            Divider()

            HStack(spacing: 16) {
                Image(systemName: "play")
                    .foregroundStyle(Color.button)
                    .frame(width: 56, height: 56)
                    .background(Color("IconBackgroundColorIconBackgroundColor"), in: RoundedRectangle(cornerRadius: 14))
                Text("التقدم")
                Spacer()
                Text(viewModel.progressText)
                    .foregroundStyle(.secondary)
            }

            Divider()

            HStack(spacing: 16) {
                Image(systemName: "person.2")
                    .foregroundStyle(Color.button)
                    .frame(width: 56, height: 56)
                    .background(Color("IconBackgroundColorIconBackgroundColor"), in: RoundedRectangle(cornerRadius: 14))
                Text("الجنس")
                Spacer()
                Picker("الجنس", selection: $viewModel.gender) {
                    ForEach(viewModel.genders, id: \.self) { gender in
                        Text(gender)
                    }
                }
                .pickerStyle(.segmented)
                .frame(width: 180)
            }
        }
        .padding(24)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 32))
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
                        Text(value, format: .number.locale(viewModel.arabic))
                            .foregroundStyle(textColor)
                            .frame(maxWidth: .infinity, minHeight: 80)
                            .background(fill, in: RoundedRectangle(cornerRadius: 24))
                            .overlay(RoundedRectangle(cornerRadius: 24).stroke(border, lineWidth: 3))
                    }
                }

                let isOther: Bool = viewModel.isCustomAmount || !viewModel.amounts.contains(viewModel.balance)

                Button {
                    viewModel.isCustomAmount = true
                } label: {
                    Text("مبلغ آخر")
                        .foregroundStyle(isOther ? Color.white : Color.text)
                        .frame(maxWidth: .infinity, minHeight: 80)
                        .background(isOther ? Color.button : Color.card, in: RoundedRectangle(cornerRadius: 24))
                        .overlay(RoundedRectangle(cornerRadius: 24).stroke(isOther ? Color.button : Color.lightLilac, lineWidth: 3))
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
        .padding(24)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 32))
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

            Text("عن التطبيق")
                .foregroundStyle(.secondary)
                .padding(.top)

            aboutCard

            Button {
                viewModel.showReset = true
            } label: {
                Label("نبدأ من جديد", systemImage: "arrow.clockwise")
                    .foregroundStyle(Color.button)
                    .frame(maxWidth: .infinity, minHeight: 72)
                    .background(Color.card, in: RoundedRectangle(cornerRadius: 32))
                    .overlay(RoundedRectangle(cornerRadius: 32).stroke(Color.button, lineWidth: 3))
            }
            .padding(.top, 24)
        }
        .frame(maxWidth: .infinity)
    }

    private var questionsCard: some View {
        VStack(spacing: 16) {
            Toggle(isOn: $viewModel.dailyAllowance) {
                HStack(spacing: 16) {
                    Image(systemName: "clock")
                        .foregroundStyle(Color.button)
                        .frame(width: 56, height: 56)
                        .background(Color("IconBackgroundColorIconBackgroundColor"), in: RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("مصروف يومي ثابت")
                            .bold()
                        Text("مبلغ منتظم يساعده على فهم الروتين اليومي")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
            }

            Divider()

            Toggle(isOn: $viewModel.childCanEdit) {
                HStack(spacing: 16) {
                    Image(systemName: "slider.horizontal.3")
                        .foregroundStyle(Color.button)
                        .frame(width: 56, height: 56)
                        .background(Color("IconBackgroundColorIconBackgroundColor"), in: RoundedRectangle(cornerRadius: 14))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("تعديل المصروف بنفسه")
                            .bold()
                        Text("منحه مساحة أكبر للاختيار عندما يكون مستعداً")
                            .font(.body)
                            .foregroundStyle(.secondary)
                    }
                }
            }
        }
        .tint(Color.button)
        .padding(24)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 32))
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
        .padding(24)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 32))
    }

    private var aboutCard: some View {
        VStack(spacing: 16) {
            Button {
            } label: {
                HStack(spacing: 16) {
                    Image(systemName: "lock.rectangle")
                        .foregroundStyle(Color.button)
                        .frame(width: 56, height: 56)
                        .background(Color("IconBackgroundColorIconBackgroundColor"), in: RoundedRectangle(cornerRadius: 14))
                    Text("تغيير رمز الأهل")
                    Spacer()
                    Image(systemName: "chevron.forward")
                        .foregroundStyle(Color.button)
                }
            }
        }
        .padding(24)
        .background(Color.card, in: RoundedRectangle(cornerRadius: 32))
    }
}

#Preview(traits: .landscapeLeft) {
    ParentSettingsView()
}
