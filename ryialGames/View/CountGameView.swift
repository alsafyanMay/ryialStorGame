//
//  CountGameView.swift
//  ryialGames
//
//  Created by Massah Abdulaziz Katzah on 12/07/1448 AH.
//

import SwiftUI

struct CountGameView: View {
    var body: some View {
        ZStack {
            Color("BackgroundColor")
                .ignoresSafeArea()
            VStack(spacing: 20) {
                ZStack {
                    VStack(spacing: 8) {
                        Text("عد معي")
                            .font(.title.bold())
                            .foregroundStyle(Color(red: 74/255, green: 46/255, blue: 111/255))

                        HStack(spacing: 8) {
                            ForEach(0..<4, id: \.self) { index in
                                Capsule()
                                    .fill(index == 0
                                          ? Color(red: 138/255, green: 112/255, blue: 173/255)
                                          : Color(red: 224/255, green: 217/255, blue: 234/255))
                                    .frame(width: index == 0 ? 28 : 16, height: 8)
                            }
                        }
                    }

                    HStack {
                        Button {
                            // الرجوع للشاشة السابقة لاحقاً
                        } label: {
                            HStack(spacing: 6) {
                                Image(systemName: "arrow.right")
                                Text("رجوع")
                            }
                            .font(.title3.bold())
                            .foregroundStyle(Color(red: 74/255, green: 46/255, blue: 111/255))
                            .padding(.horizontal, 16)
                            .frame(minHeight: 48)
                            .background(Color(red: 241/255, green: 236/255, blue: 247/255), in: Capsule())
                        }

                        Spacer()

                        Button {
                            // عرض المساعدة لاحقاً
                        } label: {
                            Image(systemName: "questionmark")
                                .font(.title3.bold())
                                .foregroundStyle(Color(red: 74/255, green: 46/255, blue: 111/255))
                                .frame(width: 48, height: 48)
                                .background(Color(red: 241/255, green: 236/255, blue: 247/255), in: Circle())
                        }
                    }
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 16)
                .background(.white)
                Spacer()
                HStack(spacing: 12) {
                    Button {
                        // تشغيل الصوت لاحقاً
                    } label: {
                        Image(systemName: "speaker.wave.2")
                            .font(.title3)
                            .foregroundStyle(Color(red: 74/255, green: 46/255, blue: 111/255))
                            .frame(width: 48, height: 48)
                            .background(Color(red: 241/255, green: 236/255, blue: 247/255), in: Circle())
                    }

                    Text("اضغط على كل واحد وعدّ معي.")
                        .font(.title2.bold())
                        .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 32)

                // هنا مربع القوارير الأبيض الموجود عندك
           

            HStack(spacing: 24) {
                // القوارير بتكون هنا
                ForEach(0..<4, id: \.self) { _ in
                    Image("WaterBottle")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 100, maxHeight: 140)
                        .padding(16)
                        .background(Color("BackgroundColor"), in: RoundedRectangle(cornerRadius: 20))
                }
            }
            .frame(maxWidth: .infinity)
            .frame(minHeight: 220)
            .background(.white, in: RoundedRectangle(cornerRadius: 24))
            .padding(.horizontal, 32)
                HStack(spacing: 20) {
                    Text("كم واحد؟")
                        .font(.title2.bold())
                        .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
                    
                    ForEach(["٣", "٤", "٥"], id: \.self) { number in
                        Button {
                            // التحقق من الإجابة لاحقاً
                        } label: {
                            Text(number)
                                .font(.largeTitle.bold())
                                .foregroundStyle(Color(red: 34/255, green: 26/255, blue: 44/255))
                                .frame(width: 88, height: 88)
                                .background(.white, in: RoundedRectangle(cornerRadius: 20))
                        }
                    }
                }
                Spacer()

                HStack {
                    Spacer()

                    Button {
                        // الانتقال للمرحلة التالية لاحقاً
                    } label: {
                        HStack(spacing: 10) {
                            Text("التالي")
                            Image(systemName: "arrow.left")
                        }
                        .font(.title3.bold())
                        .foregroundStyle(.white)
                        .frame(minWidth: 160, minHeight: 56)
                        .background(Color("ButtonColor"), in: RoundedRectangle(cornerRadius: 16))
                    }
                }
                .padding(.horizontal, 32)
                .padding(.vertical, 20)
                .background(.white)
            }
            
        }
   
    .environment(\.layoutDirection, .rightToLeft)
    }
   
    }


#Preview("أفقي", traits: .landscapeLeft) {
    CountGameView()
}

#Preview("عمودي") {
    CountGameView()
}
