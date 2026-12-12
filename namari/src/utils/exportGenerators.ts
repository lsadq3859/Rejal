import {
  AlignmentType,
  BorderStyle,
  Document,
  HeadingLevel,
  Packer,
  Paragraph,
  TextRun,
} from 'docx';
import * as XLSX from 'xlsx';
import {
  BIOGRAPHY_DATA,
  DIWANS,
  MEDIA_ITEMS,
  PHOTO_ITEMS,
  POEMS,
  RESEARCH_LOGS,
  STUDY_ARTICLES,
} from '../data/archiveData';
import type {PoemRecord} from '../types/archive';

export function getMergedPoems(userPoems: PoemRecord[] = []): PoemRecord[] {
  return [...userPoems, ...POEMS];
}

export function buildArchiveJsonPayload(userPoems: PoemRecord[] = []) {
  const allPoems = getMergedPoems(userPoems);
  return {
    meta: {
      projectTitle: 'الشاعر عبدالمحسن النمري — المكتبة الرقمية والأرشيف التوثيقي',
      preparedBy: 'إعداد وتطوير: صادق الظاهري',
      poetFullName: BIOGRAPHY_DATA.fullName,
      generatedAt: new Date().toISOString(),
      totalPoems: allPoems.length,
      totalDiwans: DIWANS.length,
      totalMedia: MEDIA_ITEMS.length,
      totalStudies: STUDY_ARTICLES.length,
      methodologyNote:
        'يعتمد الأرشيف التوثيق الصارم للمصادر والفصل بين الروايات المختلفة وعدم دمج نصوص غير متحققة.',
    },
    biography: BIOGRAPHY_DATA,
    diwans: DIWANS,
    poems: allPoems,
    media: MEDIA_ITEMS,
    photos: PHOTO_ITEMS,
    studies: STUDY_ARTICLES,
    researchSourceLogs: RESEARCH_LOGS,
  };
}

export function buildArchiveWorkbook(userPoems: PoemRecord[] = []): XLSX.WorkBook {
  const allPoems = getMergedPoems(userPoems);
  const wb = XLSX.utils.book_new();

  const poemRows = allPoems.map((p, idx) => ({
    'الرقم': idx + 1,
    'العنوان الأصلي': p.title,
    'عناوين بديلة': (p.alternativeTitles ?? []).join(' / ') || '—',
    'مطلع القصيدة': p.openingVerse,
    'التصنيف الرئيسي': p.category,
    'تصنيفات إضافية': (p.secondaryCategories ?? []).join('، ') || '—',
    'الديوان / المجموعة': p.diwan,
    'رقم الصفحة': p.diwanPage,
    'تاريخ النشر': p.publishedDate,
    'حالة التوثيق': p.verificationStatus,
    'اكتمال النص': p.fullTextAvailable ? 'نص منشور متاح' : 'مقتطف / عنوان موثق فقط',
    'المصدر الأصلي': p.sourceName,
    'رابط المصدر': p.sourceUrl,
    'رابط الوسائط': p.mediaUrl || p.localAudioPath || p.localVideoPath || '—',
    'ملاحظات مقارنة الروايات': p.variantNotes,
    'النص الموثق': p.verses.join('\n'),
  }));

  const wsPoems = XLSX.utils.json_to_sheet(poemRows);
  wsPoems['!views'] = [{rightToLeft: true}];
  wsPoems['!cols'] = [
    {wch: 6},
    {wch: 28},
    {wch: 24},
    {wch: 46},
    {wch: 18},
    {wch: 22},
    {wch: 28},
    {wch: 16},
    {wch: 18},
    {wch: 22},
    {wch: 20},
    {wch: 28},
    {wch: 40},
    {wch: 36},
    {wch: 44},
    {wch: 60},
  ];
  XLSX.utils.book_append_sheet(wb, wsPoems, 'القصائد والمصادر');

  const diwanRows = DIWANS.map((d, idx) => ({
    'الرقم': idx + 1,
    'اسم الديوان': d.title,
    'العنوان الفرعي': d.subtitle,
    'جهة النشر': d.publisher,
    'الطبعة': d.edition,
    'عدد الصفحات': d.pageCount,
    'تاريخ الإصدار': d.year,
    'مصدر الفهرسة': d.catalogSourceName,
    'رابط الفهرس': d.catalogSourceUrl,
    'ملاحظة الإتاحة والحقوق': d.availabilityNote,
  }));
  const wsDiwans = XLSX.utils.json_to_sheet(diwanRows);
  wsDiwans['!views'] = [{rightToLeft: true}];
  XLSX.utils.book_append_sheet(wb, wsDiwans, 'الدواوين والمجموعات');

  const mediaRows = [
    ...MEDIA_ITEMS.map((m, idx) => ({
      'الرقم': idx + 1,
      'النوع': m.kind === 'audio' ? 'تسجيل صوتي' : 'مقطع مرئي',
      'العنوان': m.title,
      'الأداء / الجهة': m.performer,
      'المصدر': m.sourceName,
      'الرابط الأصلي': m.originalUrl,
      'المسار المحلي بالتطبيق': m.localPath || 'رابط خارجي فقط',
      'جاهز دون إنترنت': m.isOfflineReady ? 'نعم' : 'يتطلب إنترنت',
      'الترخيص': m.licenseNote,
      'التاريخ': m.publishedDate,
    })),
    ...PHOTO_ITEMS.map((ph, idx) => ({
      'الرقم': MEDIA_ITEMS.length + idx + 1,
      'النوع': 'صورة فوتوغرافية',
      'العنوان': ph.title,
      'الأداء / الجهة': 'صورة أرشيفية للشاعر',
      'المصدر': ph.sourceName,
      'الرابط الأصلي': ph.sourceUrl,
      'المسار المحلي بالتطبيق': ph.localPath,
      'جاهز دون إنترنت': 'نعم',
      'الترخيص': ph.verificationNote,
      'التاريخ': 'أرشيف صحفي موثق',
    })),
  ];
  const wsMedia = XLSX.utils.json_to_sheet(mediaRows);
  wsMedia['!views'] = [{rightToLeft: true}];
  XLSX.utils.book_append_sheet(wb, wsMedia, 'الوسائط والصور');

  const sourceRows = RESEARCH_LOGS.map((s, idx) => ({
    'الرقم': idx + 1,
    'المصدر': s.name,
    'الرابط': s.url,
    'حالة الوصول': s.accessStatus,
    'خلاصة التوثيق والنتائج': s.findings,
  }));
  const wsSources = XLSX.utils.json_to_sheet(sourceRows);
  wsSources['!views'] = [{rightToLeft: true}];
  XLSX.utils.book_append_sheet(wb, wsSources, 'سجل المصادر والبحث');

  return wb;
}

function rtlParagraph(
  text: string,
  options?: {
    bold?: boolean;
    size?: number;
    color?: string;
    heading?: (typeof HeadingLevel)[keyof typeof HeadingLevel];
    spacingAfter?: number;
    borderBottom?: boolean;
  },
) {
  return new Paragraph({
    bidirectional: true,
    alignment: AlignmentType.RIGHT,
    heading: options?.heading,
    spacing: {after: options?.spacingAfter ?? 120, line: 320},
    border: options?.borderBottom
      ? {
          bottom: {
            color: 'B88A38',
            space: 6,
            style: BorderStyle.SINGLE,
            size: 6,
          },
        }
      : undefined,
    children: [
      new TextRun({
        text,
        bold: options?.bold ?? false,
        size: options?.size ?? 24,
        color: options?.color ?? '1E1A15',
        font: 'Amiri',
        rightToLeft: true,
      }),
    ],
  });
}

export function buildDocumentaryWordDoc(userPoems: PoemRecord[] = []): Document {
  const allPoems = getMergedPoems(userPoems);
  const children: Paragraph[] = [
    rtlParagraph('الأرشيف التوثيقي الشامل: الشاعر عبدالمحسن حسين النمري', {
      bold: true,
      size: 40,
      color: '8C6218',
      heading: HeadingLevel.TITLE,
      spacingAfter: 160,
      borderBottom: true,
    }),
    rtlParagraph(
      `إعداد وتطوير: صادق الظاهري — موسوعة رقمية محققة تضم السيرة الذاتية، الدواوين، ${allPoems.length} عملاً شعرياً وزاملاً، الوسائط السمعية والبصرية، والدراسات النقدية وفق منهج توثيقي مقارن.`,
      {size: 24, color: '4A4034', spacingAfter: 240},
    ),

    rtlParagraph('أولاً: السيرة الذاتية والمسيرة الشعرية', {
      bold: true,
      size: 30,
      color: '8C6218',
      heading: HeadingLevel.HEADING_1,
      borderBottom: true,
    }),
    rtlParagraph(`الاسم الكامل: ${BIOGRAPHY_DATA.fullName}`, {bold: true}),
    rtlParagraph(`الألقاب الشائعة: ${BIOGRAPHY_DATA.knownAs.join('، ')}`),
    rtlParagraph(`الميلاد: ${BIOGRAPHY_DATA.birthYear} — ${BIOGRAPHY_DATA.birthPlace}`),
    rtlParagraph(`الاستشهاد: ${BIOGRAPHY_DATA.martyrdomYear}`),
    rtlParagraph(`ملخص التجربة: ${BIOGRAPHY_DATA.summary}`),
    rtlParagraph(`الإرث الأسري والشعري: ${BIOGRAPHY_DATA.familyLegacy}`),
    ...BIOGRAPHY_DATA.milestones.map((m) =>
      rtlParagraph(`• ${m.period} — ${m.title}: ${m.detail}`),
    ),

    rtlParagraph('ثانياً: فهرس الدواوين والمجموعات الشعرية', {
      bold: true,
      size: 30,
      color: '8C6218',
      heading: HeadingLevel.HEADING_1,
      borderBottom: true,
    }),
    ...DIWANS.flatMap((d, idx) => [
      rtlParagraph(`${idx + 1}. ${d.title} (${d.subtitle})`, {bold: true, size: 26}),
      rtlParagraph(
        `الناشر: ${d.publisher} | الطبعة: ${d.edition} | الصفحات: ${d.pageCount} | الفهرسة: ${d.catalogSourceUrl}`,
      ),
      rtlParagraph(`الوصف: ${d.description}`),
      rtlParagraph(`إتاحة النص: ${d.availabilityNote}`, {color: '5B4F41', spacingAfter: 180}),
    ]),

    rtlParagraph('ثالثاً: متن القصائد والزوامل الموثقة', {
      bold: true,
      size: 30,
      color: '8C6218',
      heading: HeadingLevel.HEADING_1,
      borderBottom: true,
    }),
  ];

  allPoems.forEach((poem, idx) => {
    children.push(
      rtlParagraph(`${idx + 1}. ${poem.title}`, {
        bold: true,
        size: 28,
        color: '8C6218',
        heading: HeadingLevel.HEADING_2,
        spacingAfter: 80,
      }),
      rtlParagraph(
        `التصنيف: ${poem.category} | الديوان: ${poem.diwan} (${poem.diwanPage}) | التوثيق: ${poem.verificationStatus}`,
        {size: 22, color: '5C5042'},
      ),
      rtlParagraph(`المصدر: ${poem.sourceName} — ${poem.sourceUrl} (${poem.publishedDate})`, {
        size: 20,
        color: '6E6050',
      }),
      rtlParagraph(`المطلع: ${poem.openingVerse}`, {bold: true, size: 24}),
    );

    if (poem.verses.length > 0) {
      poem.verses.forEach((verse) => {
        children.push(rtlParagraph(verse, {size: 24, spacingAfter: 60}));
      });
    } else {
      children.push(
        rtlParagraph(
          poem.fullTextNote || 'النص الكامل غير منشور رقمياً في المصادر المتاحة.',
          {size: 22, color: '7A5C2E'},
        ),
      );
    }

    children.push(
      rtlParagraph(`ملاحظات التحقق ومقارنة الروايات: ${poem.variantNotes}`, {
        size: 20,
        color: '554B3F',
        spacingAfter: 200,
        borderBottom: true,
      }),
    );
  });

  children.push(
    rtlParagraph('رابعاً: الدراسات والمقالات وسجل المصادر', {
      bold: true,
      size: 30,
      color: '8C6218',
      heading: HeadingLevel.HEADING_1,
      borderBottom: true,
    }),
    ...STUDY_ARTICLES.flatMap((st, idx) => [
      rtlParagraph(`${idx + 1}. ${st.title} — بقلم: ${st.author}`, {bold: true, size: 25}),
      rtlParagraph(`المصدر: ${st.sourceName} (${st.publishedDate}) — ${st.sourceUrl}`, {size: 20}),
      rtlParagraph(st.summary, {spacingAfter: 160}),
    ]),
  );

  return new Document({
    creator: 'أرشيف الشاعر عبدالمحسن النمري',
    title: 'الأرشيف التوثيقي الشامل للشاعر عبدالمحسن النمري',
    sections: [{properties: {}, children}],
  });
}

export function buildResearchReportMarkdown(): string {
  const lines = [
    '# التقرير البحثي والتوثيقي — أرشيف الشاعر عبدالمحسن حسين النمري',
    '',
    '## 1. نطاق البحث والمنهجية',
    'شمل البحث التوثيقي مراجعة المصادر العشرة الواردة في خطة البحث بالإضافة إلى أكثر من اثني عشر مصدراً إضافياً في الصحافة اليمنية والمكتبات الرقمية وموقع الإعلام الحربي اليمني (mmy.ye) ذي الرخصة العامة الصريحة «وقف للاستخدام العام».',
    '',
    '## 2. نتائج التحقق الببليوغرافي والتاريخي',
    `- **الاسم الكامل:** ${BIOGRAPHY_DATA.fullName}`,
    `- **الميلاد:** ${BIOGRAPHY_DATA.birthYear} — ${BIOGRAPHY_DATA.birthPlace}`,
    `- **الاستشهاد:** ${BIOGRAPHY_DATA.martyrdomYear}`,
    '- **الديوان الجامع:** «جهاد القوافي: مجموعات شعرية»، الطبعة الثانية المزيدة والمنقحة (298 صفحة)، مؤسسة الشهيد زيد علي مصلح للطباعة والنشر والتوزيع — صعدة (فهرس Aleph 990034994910205171).',
    '- **المجموعة المبكرة:** «ديوان بداية الأحداث» الموثق في قراءة ذمار نيوز (96094)، ومنه قصيدة «ثوري يا عواطف واغضبي».',
    '',
    '## 3. الملاحظات النقدية وتفادي التداخل النصي',
    '1. **الفصل بين الوالد والنجل:** تم التحقق من عدم خلط قصائد الشاعر الشهيد عبدالمحسن النمري (ت. 2007م) بقصائد نجله الشاعر **بندر بن عبدالمحسن النمري** (نشط بعد 2015م)، باستثناء الزوامل المشتركة المنسوبة للوالد والابن صراحةً في المصدر كزامل «حدد الوقت».',
    '2. **فصل النصوص الملتصقة في المواقع الإخبارية:** لوحظ في بعض المواقع دمج قصيدة «اللي ما يريد العز ما يستاهله» (قافية اللام والهاء) مع خاتمة «داعي الحق» (قافية التاء/الياء)، فتم فصلهما مع تدوين الاختلاف.',
    '3. **رصد التباين الزمني (Anachronism Audit):** نصوص «قاطع التضليل» (تذكر قناة الحدث المنشأة 2012م ومواقع التواصل) و«كذاب اليمامة» (تشير لأحداث 2017م) وُسمت بحالة `نسبة غير مؤكدة` مع تنبيه تاريخي واضح.',
    '4. **الوسائط الحقيقية والمجانية:** اعتمدنا صورة فوتوغرافية حقيقية واحدة متطابقة البصمة والملف عبر مصدرين مستقلين (`ذمار نيوز` و`26 سبتمبر نت`)، و7 مواد صوتية ومرئية محلية مرخصة من `mmy.ye` و`يمانيون`.',
    '',
    '## 4. سجل فحص المصادر والروابط',
    ...RESEARCH_LOGS.map(
      (log, i) => `${i + 1}. **${log.name}** (${log.accessStatus}): ${log.findings}\n   - الرابط: ${log.url}`,
    ),
  ];
  return lines.join('\n');
}

export function buildResearchReportWordDoc(): Document {
  const children: Paragraph[] = [
    rtlParagraph('التقرير البحثي والتوثيقي — مشروع الشاعر عبدالمحسن النمري', {
      bold: true,
      size: 36,
      color: '8C6218',
      heading: HeadingLevel.TITLE,
      borderBottom: true,
    }),
    rtlParagraph(
      'إعداد وتطوير: صادق الظاهري — يتضمن هذا التقرير خلاصة التحقيق الببليوغرافي، وحالات الوصول إلى المصادر، والفصل بين الروايات، وضوابط التحقق من نسبة القصائد والصور والوسائط.',
      {size: 24, color: '4A4034'},
    ),
    rtlParagraph('أولاً: خلاصة التحقيق في الروايات ونسبة النصوص', {
      bold: true,
      size: 28,
      color: '8C6218',
      borderBottom: true,
    }),
    rtlParagraph(
      '1. التفريق الدقيق بين الشاعر الشهيد عبدالمحسن النمري (استشهد 2007م) ونجله الشاعر بندر عبدالمحسن النمري؛ وعدم نسبة نصوص الابن للأب إلا في العمل المشترك الموثق رسمياً («حدد الوقت»).',
    ),
    rtlParagraph(
      '2. فصل القصائد التي دُمجت سهواً في النشر الصحفي مثل قصيدة «اللي ما يريد العز» عن نهاية «داعي الحق»، وتوثيق اختصار «ثوري يا عواطف واغضبي» إنشادياً باسم «حيا بداعي الموت».',
    ),
    rtlParagraph(
      '3. التحفظ التوثيقي بوسم «نسبة غير مؤكدة» على النصوص المتداولة التي تتضمن إشارات زمنية متأخرة عن عام 2007م مثل «قاطع التضليل» و«كذاب اليمامة».',
    ),
    rtlParagraph(
      '4. اقتصار قسم الصور على الصورة الفوتوغرافية الحقيقية المتطابقة عبر ذمار نيوز وصحيفة 26 سبتمبر نت دون استخدام أي صور تخيلية أو مولدة للوجه.',
    ),
    rtlParagraph('ثانياً: جدول مراجعة المصادر والروابط', {
      bold: true,
      size: 28,
      color: '8C6218',
      borderBottom: true,
    }),
    ...RESEARCH_LOGS.flatMap((log, idx) => [
      rtlParagraph(`${idx + 1}. ${log.name} — [${log.accessStatus}]`, {bold: true, size: 24}),
      rtlParagraph(`النتيجة: ${log.findings}`),
      rtlParagraph(`الرابط: ${log.url}`, {size: 20, color: '6A5D4D', spacingAfter: 140}),
    ]),
  ];

  return new Document({
    creator: 'أرشيف الشاعر عبدالمحسن النمري',
    title: 'التقرير البحثي والتوثيقي',
    sections: [{properties: {}, children}],
  });
}

export function buildUserGuideMarkdown(): string {
  return [
    '# دليل الاستخدام — تطبيق وموسوعة «الشاعر عبدالمحسن النمري»',
    'إعداد وتطوير: صادق الظاهري',
    '',
    '## 1. أقسام التطبيق الرئيسية',
    '- **الرئيسية:** لوحة مدخل الأرشيف، استكمال آخر قصيدة قرأتها، ملخص التوثيق، والوصول السريع للتصنيفات العشرة.',
    '- **السيرة الذاتية:** المحطات الزمنية لحياة الشاعر منذ ولادته في صعدة 1973م حتى استشهاده 2007م وإرثه الشعري.',
    '- **المكتبة الشعرية والزوامل:** استعراض كافة القصائد والزوامل مع التصفية حسب التصنيفات العشرة، الديوان، وحالة التحقق.',
    '- **الدواوين والمجموعات:** البطاقات الببليوغرافية لديوان «جهاد القوافي» (298 صفحة) و«بداية الأحداث» وأرشيف الإعلام الحربي.',
    '- **الصوتيات والمرئيات والصور:** مشغلات سمعية وبصرية محلية تعمل دون إنترنت للملفات المضمنة، مع تمييز واضح للروابط الخارجية التي تتطلب اتصالاً.',
    '- **الدراسات والمقالات:** قراءات نقدية وسيرية مع مقتطفات موثقة وروابطها الأصلية.',
    '- **المفضلة والبحث الشامل:** حفظ القصائد المفضلة محلياً مع البحث الفوري في العناوين والمطالع والأبيات.',
    '',
    '## 2. ميزات قارئ القصائد والإضافة المحلية',
    '- التحكم بحجم خط القراءة (من 16 إلى 32 نقطة) والتبديل بين الوضع الليلي التراثي (أسود وذهبي) والوضع الورقي النهاري.',
    '- نسخ القصيدة أو المقتطف الموثق ومشاركته مع ذكر المصدر الأصلي.',
    '- زر «إضافة عمل أو رواية جديدة» لإدخال قصائد أو مقتطفات محلياً في جهازك وتحديث قاعدة البيانات الخاصة بك.',
    '',
    '## 3. التثبيت على الهاتف والعمل دون إنترنت (PWA)',
    '- في متصفح Chrome على نظام Android أو الحاسوب: اضغط زر **تثبيت التطبيق** في الشريط العلوي لتثبيت الموسوعة كتطبيق مستقل يعمل دون إنترنت.',
    '- في متصفح Safari على نظام iOS: اضغط زر المشاركة ثم «إضافة إلى الشاشة الرئيسية».',
    '- الملفات الصوتية والمرئية الموسومة بعبارة «جاهز دون إنترنت» مخزنة محلياً وتعمل في وضع الطيران بعد التثبيت، أما الروابط الخارجية فتتطلب اتصالاً بالإنترنت.',
    '',
    '## 4. تنزيل المخرجات التوثيقية',
    'من قسم **المخرجات والتوثيق** يمكنك تنزيل نسخة محدثة من قاعدة البيانات (`JSON`)، والفهرس الإحصائي (`Excel .xlsx`)، والديوان الموثق (`Word .docx`)، والتقرير البحثي ودليل الاستخدام في أي وقت حتى دون إنترنت.',
  ].join('\n');
}

export function buildUserGuideWordDoc(): Document {
  const sections = buildUserGuideMarkdown().split('\n');
  const children = sections
    .filter((line) => line.trim().length > 0)
    .map((line) => {
      if (line.startsWith('# ')) {
        return rtlParagraph(line.replace('# ', ''), {
          bold: true,
          size: 36,
          color: '8C6218',
          heading: HeadingLevel.TITLE,
          borderBottom: true,
        });
      }
      if (line.startsWith('## ')) {
        return rtlParagraph(line.replace('## ', ''), {
          bold: true,
          size: 28,
          color: '8C6218',
          heading: HeadingLevel.HEADING_1,
          borderBottom: true,
        });
      }
      return rtlParagraph(line.replace(/\*\*/g, ''), {size: 24, spacingAfter: 100});
    });

  return new Document({
    creator: 'أرشيف الشاعر عبدالمحسن النمري',
    title: 'دليل استخدام تطبيق الشاعر عبدالمحسن النمري',
    sections: [{properties: {}, children}],
  });
}

function triggerDownload(blob: Blob, filename: string) {
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  setTimeout(() => URL.revokeObjectURL(url), 1500);
}

export function downloadArchiveJson(userPoems: PoemRecord[] = []) {
  const payload = buildArchiveJsonPayload(userPoems);
  const blob = new Blob([JSON.stringify(payload, null, 2)], {
    type: 'application/json;charset=utf-8',
  });
  triggerDownload(blob, 'namari_archive_database.json');
}

export function downloadArchiveExcel(userPoems: PoemRecord[] = []) {
  const wb = buildArchiveWorkbook(userPoems);
  const buffer = XLSX.write(wb, {bookType: 'xlsx', type: 'array'});
  const blob = new Blob([buffer], {
    type: 'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
  });
  triggerDownload(blob, 'namari_poems_index.xlsx');
}

export async function downloadArchiveWord(userPoems: PoemRecord[] = []) {
  const doc = buildDocumentaryWordDoc(userPoems);
  const blob = await Packer.toBlob(doc);
  triggerDownload(blob, 'namari_documentary_archive.docx');
}

export async function downloadResearchReportWord() {
  const doc = buildResearchReportWordDoc();
  const blob = await Packer.toBlob(doc);
  triggerDownload(blob, 'namari_research_report.docx');
}

export async function downloadUserGuideWord() {
  const doc = buildUserGuideWordDoc();
  const blob = await Packer.toBlob(doc);
  triggerDownload(blob, 'namari_user_guide.docx');
}
