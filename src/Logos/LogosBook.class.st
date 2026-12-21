"
I am the root of the Logos book model: a book has a title and holds its parts, characters, episodes and resources. I answer the parts in treeChildren so the tree view of the book browser can display me. I also provide the Wutan seed through newWutan.
"
Class {
	#name : 'LogosBook',
	#superclass : 'LogosTreeItem',
	#instVars : [
		'parts',
		'characters',
		'episodes',
		'resources',
		'rootFolder'
	],
	#classVars : [
		'DefaultBooksFolder'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'accessing' }
LogosBook class >> defaultBooksFolder [
	"Answer the folder under which books without an explicit folder are kept."

	^ DefaultBooksFolder ifNil: [ DefaultBooksFolder := (FileLocator imageDirectory / 'logos-books') ensureCreateDirectory ]
]

{ #category : 'accessing' }
LogosBook class >> defaultBooksFolder: aFileReferenceOrNil [
	"Install the default folder for unrooted books (nil restores the standard location below the image directory)."

	DefaultBooksFolder := aFileReferenceOrNil
]

{ #category : 'instance creation' }
LogosBook class >> loadFrom: aRootFolder [
	"Answer a new LogosBook rebuilt from the folder tree below aRootFolder."

	^ LogosStore readBookFrom: aRootFolder

]

{ #category : 'instance creation' }
LogosBook class >> newWutan [
	"Answer the seed book of the Wutan history project, preloaded with the lineage part, its two chapters, the Li Shuwen and Liu Yunqiao sheets and the founding episode; all content is in English."

	| book episode liShuwen liuYunqiao part |
	book := self titled: 'Wutan, a school of Taiwanese kung fu'.
	part := LogosPart new title: 'Part one: origins and the lineage'.
	part addChapter: (LogosChapter new
			 title: 'The founding of Wutan';
			 text: '# The founding of Wutan

'
				 ,
					 'In June 1971 Liu Yunqiao published the first issue of the martial arts magazine Wu Tan in Taipei, and the training classes attached to it grew into the Wu Tan Guoshu Promotion Center (the Wutan school); the organization table of the association records the founding as July 15, 1971.

' , 'Source (official biography): Taipei Wutan, Liu Yunqiao https://www.wutan.tw/character/lui.htm

' , 'Source (founding date): Wu Tan association organization table https://www.wutang.tw/organization.php

'
				 ,
					 'Sources (year 1971): Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao ; Wikipedia Chinese, 刘云樵 https://zh.wikipedia.org/wiki/%E5%88%98%E4%BA%91%E6%A8%B5').
	part addChapter: (LogosChapter new
			 title: 'Li Shuwen, the divine spear';
			 text: '# Li Shuwen, the divine spear

'
				 ,
					 'Li Shuwen was a master of Bajiquan and Piguazhang from Cangzhou, Hebei, nicknamed the Divine Spear; the English entry records him as born in 1864 and the Chinese entry as born in 1862, both agreeing that he died on January 24, 1934.

' , 'Source: Wikipedia English, Li Shuwen https://en.wikipedia.org/wiki/Li_Shuwen

' , 'Source: Wikipedia Chinese (zh-TW rendering), 李書文 https://zh.wikipedia.org/zh-tw/%E6%9D%8E%E4%B9%A6%E6%96%87').
	book addPart: part.
	liShuwen := LogosCharacter named: 'Li Shuwen'.
	liShuwen
		birthDate: '1862 (some sources 1864)';
		birthPlace: 'Wangnanliang Village, Cangzhou, Hebei';
		deathDate: '1934';
		portraitUrl: 'https://en.wikipedia.org/wiki/Special:FilePath/Li_Shuwen.png';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang'.
	liuYunqiao := LogosCharacter named: 'Liu Yunqiao'.
	liuYunqiao
		birthDate: '1909';
		birthPlace: 'Jibeitou Village, Cangzhou, Hebei';
		deathDate: '1992-01-24';
		portraitUrl: 'https://www.wutan.tw/pic/lui.jpg';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang'.
	liuYunqiao knowsMaster: liShuwen.
	book addCharacter: liShuwen.
	book addCharacter: liuYunqiao.
	episode := LogosEpisode titled: 'Founding of Wutan'.
	episode
		date: 'June 1971';
		place: 'Jilin Road, Taipei, Taiwan';
		latitude: '25.0628';
		longitude: '121.5490';
		context: 'Taiwan in the 1970s';
		impact: 'Taiwanese institutional home of the Bajiquan tradition of Liu Yunqiao';
		addParticipant: liuYunqiao;
		narration:
			'In June 1971 the martial arts magazine Wu Tan was published for the first time in Taipei, and the training classes attached to it grew into the Wu Tan Guoshu Promotion Center, the school known in English as Wutan; the association records July 15, 1971 as the founding of the organization. (Sources: Taipei Wutan official biography of Liu Yunqiao https://www.wutan.tw/character/lui.htm ; Wutan association organization table https://www.wutang.tw/organization.php ; Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao)'.
	book addEpisode: episode.
	^ book
]

{ #category : 'instance creation' }
LogosBook class >> newWutanFull [
	"Answer the complete Wutan project book: the seed of newWutan enriched with English biographies citing their sources, the full lineage and worldwide school masters, dated episodes with places and Google Maps coordinates, the part documenting the Wutan schools of the world and the register of consulted sources."

	^ self newWutan completeWutanContent
]

{ #category : 'adding' }
LogosBook >> addCharacter: aLogosCharacter [

	characters add: aLogosCharacter
]

{ #category : 'adding' }
LogosBook >> addEpisode: aLogosEpisode [

	episodes add: aLogosEpisode
]

{ #category : 'book commands' }
LogosBook >> addNewChapterToPart: aLogosPart [
	"Create and add a new empty chapter with a generated title to aLogosPart; answer it." 
	| newChapter |
	newChapter := LogosChapter new title: ('Chapter ', ((aLogosPart chapters size + 1) printString)).
	aLogosPart addChapter: newChapter.
	^ newChapter
]

{ #category : 'book commands' }
LogosBook >> addNewPart [
	"Create and add a new empty part with a generated title; answer it."
	| newPart |
	newPart := LogosPart new title: ('Part ' , ((self parts size + 2) printString)).
	self addPart: newPart.
	^ newPart
]

{ #category : 'adding' }
LogosBook >> addPart: aLogosPart [

	parts add: aLogosPart
]

{ #category : 'adding' }
LogosBook >> addResource: aLogosResource [

	resources add: aLogosResource
]

{ #category : 'adding' }
LogosBook >> addWutanEpisodes [
	"Add every story episode of the Wutan project: mainland China, Taiwan and the worldwide schools, each with date, place, coordinates and sources."

	self addWutanEpisodesInChina.
	self addWutanEpisodesInTaiwan.
	self addWutanEpisodesOfSchools
]

{ #category : 'adding' }
LogosBook >> addWutanEpisodesInChina [
	"Add the episodes of the Wutan story that happen in mainland China, each with date, place, coordinates and sources."

	| liShuwen liuYunqiao huoDiange zhangXiangsan |
	liShuwen := self characterNamed: 'Li Shuwen' ifAbsent: [ ^ self ].
	liuYunqiao := self characterNamed: 'Liu Yunqiao' ifAbsent: [ ^ self ].
	huoDiange := self characterNamed: 'Huo Diange' ifAbsent: [ ^ self ].
	zhangXiangsan := self characterNamed: 'Zhang Xiangsan' ifAbsent: [ ^ self ].
	self addEpisode: ((LogosEpisode titled: 'Liu Yunqiao becomes disciple of Li Shuwen')
			 date: '1916';
			 place: 'Jibeitou Village, Cangzhou, Hebei';
			 latitude: '38.2572';
			 longitude: '116.9949';
			 context: 'The Liu household of Cangzhou';
			 impact: 'The last closed-door line of the Divine Spear';
			 narration:
				 'In 1916, when Liu Yunqiao was seven or eight years old, his father invited Li Shuwen to teach at the family compound of Jibeitou in Cangzhou, and the boy became his closed-door disciple, learning Bajiquan, Piguazhang and the Liuhe Daqiang spear. (Sources: Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao ; Taipei Wutan official biography https://www.wutan.tw/character/lui.htm)';
			 addParticipant: liShuwen;
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The training at the Liu estate')
			 date: '1916 - 1931';
			 place: 'Cangzhou, Hebei';
			 latitude: '38.3037';
			 longitude: '116.8452';
			 context: 'North China of the warlords';
			 narration:
				 'The training at the Liu estate in Cangzhou was severe and almost monastic: postures held for long times, the short power of baji, the spear from the first day and repetition until precision; the first three years produced only the Xiao Baji form. (Sources: Wikipedia Spanish, Liu Yunqiao https://es.wikipedia.org/wiki/Liu_Yunqiao ; Taipei Wutan official biography https://www.wutan.tw/character/lui.htm)';
			 addParticipant: liShuwen;
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Travels in Shandong and the Little Overlord')
			 date: '1931';
			 place: 'Huangxian County (Longkou), Shandong';
			 latitude: '37.6451';
			 longitude: '120.5234';
			 context: 'Li Shuwen as chief instructor of the Shandong Guoshu Museum';
			 impact: 'The nickname of Little Overlord of Shandong';
			 narration:
				 'In 1931 Li Shuwen answered the invitation of Li Jinglin to head the Shandong Guoshu Museum, with Liu Yunqiao accompanying him; staying with general Zhang Xiangwu at Huangxian, Liu defeated challengers in duels of fist and weapons and earned the nickname of Little Overlord of Shandong, and there he also met the mantis master Ding Zicheng and the bagua master Gong Baotian, whom he followed to Yantai. (Sources: Taipei Wutan official biography https://www.wutan.tw/character/lui.htm ; Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao ; Wutan Japan history https://www.wutan-japan.com/contents/ryakureki.html)';
			 addParticipant: liShuwen;
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Death of Li Shuwen')
			 date: '1934';
			 place: 'Weixian (Weifang), Shandong';
			 latitude: '36.7321';
			 longitude: '119.1618';
			 context: 'The loss of the divine spear';
			 narration:
				 'The Divine Spear died of poisoning in an inn at Weixian, Shandong, according to the Cangzhou annals and the account of the Liu Yunqiao line, while the account of the Li family places a natural death by cerebral hemorrhage in June 1934 at the home of the adopted son Li Dongtang in Tianjin Xiaozhan; the encyclopedia entries date his death to January 24, 1934. (Sources: Wikipedia Chinese, 李書文 https://zh.wikipedia.org/zh-tw/%E6%9D%8E%E4%B9%A6%E6%96%87 ; Taipei Wutan official biography https://www.wutan.tw/character/lui.htm ; Wikipedia English, Li Shuwen https://en.wikipedia.org/wiki/Li_Shuwen)';
			 addParticipant: liShuwen;
			 addParticipant: huoDiange;
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The duel with Ota Tokusaburo in Tianjin')
			 date: '1936';
			 place: 'Tianjin';
			 latitude: '39.1256';
			 longitude: '117.1902';
			 context: 'Japanese kendo master challenges';
			 impact: 'Fame in the Tianjin martial world';
			 narration:
				 'In 1936 in Tianjin Liu Yunqiao answered the public challenge of Ota Tokusaburo, a high kendo teacher of the Japanese army, defeating him with wooden swords in the French park and appearing in the newspapers of the time. (Source: Taipei Wutan official biography https://www.wutan.tw/character/lui.htm)';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The war years and the nationalist army')
			 date: '1937 - 1949';
			 place: 'Xi an, Shaanxi';
			 latitude: '34.3416';
			 longitude: '108.9398';
			 context: 'Anti-Japanese war and Chinese civil war';
			 narration:
				 'Liu Yunqiao entered the war in 1937 through the military academy at Fengxiang, Shaanxi, rose from platoon leader to colonel, was captured at Yuncheng and escaped across the Yellow River, and served in intelligence and staff positions in the west of China until the nationalist defeat of 1949. (Sources: Wikipedia Chinese, 刘云樵 https://zh.wikipedia.org/wiki/%E5%88%98%E4%BA%91%E6%A8%B5 ; Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao)';
			 addParticipant: liuYunqiao;
			 yourself)
]

{ #category : 'adding' }
LogosBook >> addWutanEpisodesInTaiwan [
	"Add the episodes of the Wutan story that happen in Taiwan, each with date, place, coordinates and sources."

	| liuYunqiao adamHsu linZhongxi suYuchang daiShizhe zhangXiangsan masaru wong chen lu zhangGuanghong |
	liuYunqiao := self characterNamed: 'Liu Yunqiao' ifAbsent: [ ^ self ].
	adamHsu := self characterNamed: 'Adam Hsu' ifAbsent: [ ^ self ].
	linZhongxi := self characterNamed: 'Lin Zhongxi' ifAbsent: [ ^ self ].
	suYuchang := self characterNamed: 'Su Yuchang' ifAbsent: [ ^ self ].
	daiShizhe := self characterNamed: 'Dai Shizhe' ifAbsent: [ ^ self ].
	zhangXiangsan := self characterNamed: 'Zhang Xiangsan' ifAbsent: [ ^ self ].
	masaru := self characterNamed: 'Masaru Oyanagi' ifAbsent: [ ^ self ].
	wong := self characterNamed: 'Kurt Wong' ifAbsent: [ ^ self ].
	chen := self characterNamed: 'Chen Changlin' ifAbsent: [ ^ self ].
	lu := self characterNamed: 'Lu Chang-Guei' ifAbsent: [ ^ self ].
	zhangGuanghong := self characterNamed: 'Zhang Guanghong' ifAbsent: [ ^ self ].
	self addEpisode: ((LogosEpisode titled: 'Liu Yunqiao arrives in Taiwan')
			 date: '1949';
			 place: 'Taipei, Taiwan';
			 latitude: '25.0330';
			 longitude: '121.5654';
			 context: 'The nationalist retreat';
			 impact: 'The Bajiquan of the Cangzhou line came to Taiwan';
			 narration:
				 'With the nationalist retreat of 1949 Liu Yunqiao arrived in Taiwan with the army, as commander of a paratroop training battalion and later in personnel offices of the high command; the Bajiquan of Cangzhou, until then almost unknown in the island, came with him. (Sources: Wikipedia Chinese, 刘云樵 https://zh.wikipedia.org/wiki/%E5%88%98%E4%BA%91%E6%A8%B5 ; Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao)';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Meeting Zhang Xiangsan at the New Park of Taipei')
			 date: '1966';
			 place: '228 Peace Memorial Park, Taipei';
			 latitude: '25.0405';
			 longitude: '121.5140';
			 context: 'The martial circles of Taipei';
			 narration:
				 'In 1966 an exchange between friends of Cangzhou and of Tianjin led Liu Yunqiao to Zhang Xiangsan, the only transmitter of Liuhetanglang in Taiwan, who taught thirty years at the New Park of Taipei; the two martial brothers of the Shandong line met and Liu Yunqiao returned to the Taiwanese martial world. (Source: Taipei Wutan official biography https://www.wutan.tw/character/lui.htm)';
			 addParticipant: liuYunqiao;
			 addParticipant: zhangXiangsan;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Instructor of the presidential guard')
			 date: '1967 - 1968';
			 place: 'Presidential Office Building, Taipei';
			 latitude: '25.0407';
			 longitude: '121.5123';
			 context: 'The guard room of the presidential palace';
			 narration:
				 'In 1967 the guard room of the presidential palace was reorganized under general Kong Lingsheng, and in 1968, after a martial mission to Malaysia, Liu Yunqiao was summoned by Chiang Kai-shek and became security consultant and instructor of Bajiquan for the presidential guards; the same year he was deputy leader of the national guoshu team that visited Malaysia raising funds for its Social Research Institute. (Sources: Wikipedia Chinese, 刘云樵 https://zh.wikipedia.org/wiki/%E5%88%98%E4%BA%91%E6%A8%B5 ; Taipei Wutan official biography https://www.wutan.tw/character/lui.htm)';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Classes in Manila')
			 date: '1970';
			 place: 'Manila, Philippines';
			 latitude: '14.5995';
			 longitude: '120.9842';
			 context: 'Teaching abroad before Wutan';
			 narration:
				 'In 1970 Liu Yunqiao travelled to Manila, where he opened classes of taijiquan, baguazhang and the Kunwu sword, joining charity performances for the flood victims of the Philippines. (Sources: Taipei Wutan official biography https://www.wutan.tw/character/lui.htm ; Wikipedia Chinese, 刘云樵)';
			 addParticipant: liuYunqiao;
			 yourself).

	self addEpisode: ((LogosEpisode titled: 'The Wutan generations')
			 date: '1971 - 1979';
			 place: 'Taipei, Taiwan';
			 latitude: '25.0330';
			 longitude: '121.5654';
			 context: 'The first students of the center';
			 narration:
				 'The first generation of Wutan students in Taipei, among them Adam Hsu, Su Yu-chang and Dai Shizhe in the Wu generation, received the full program of the center and dispersed it across Taiwan and abroad; the disciple generations follow the poem of Liu Yunqiao, Wu, Tan, Guang, Hui, Zhao, Yao, Huan, Yu, Shu, De, Jian, Xiu, Dao, Guan, Gu, Jin, with the Wu and Tan generations covering 1971 to 1987 and the later characters advancing about every five years. (Sources: Taipei Wutan profiles https://www.wutan.tw/character/shugi.htm ; Wutan association organization table https://www.wutang.tw/organization.php ; Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao)';
			 addParticipant: liuYunqiao;
			 addParticipant: adamHsu;
			 addParticipant: suYuchang;
			 addParticipant: daiShizhe;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The instructors course of Chiang Ching-kuo')
			 date: '1978';
			 place: 'Taipei, Taiwan';
			 latitude: '25.0330';
			 longitude: '121.5654';
			 context: 'The Lianzhibu boxing teachers course';
			 narration:
				 'In 1978 Liu Yunqiao served as coach in the boxing teachers course of the joint fingers section organized by Chiang Ching-kuo, training four groups of students, among them the Seven Seas guards that formed the presidential guard of Chiang Ching-kuo. (Sources: Wikipedia Chinese, 刘云樵 https://zh.wikipedia.org/wiki/%E5%88%98%E4%BA%91%E6%A8%B5 ; Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao)';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Visits to the American and Japanese branches')
			 date: '1982 - 1983';
			 place: 'Tokyo, Japan';
			 latitude: '35.7304';
			 longitude: '139.7110';
			 context: 'The federation of branches grows';
			 narration:
				 'In 1982 Liu Yunqiao opened a coaching class of Wutan and visited the American branch, and in 1983 he visited the Japanese branch in Tokyo; by then the first overseas branches had been set up by his disciples. (Sources: Wikipedia Chinese, 刘云樵 https://zh.wikipedia.org/wiki/%E5%88%98%E4%BA%91%E6%A8%B5 ; Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao)';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The Bajiquan Committee of the ROC')
			 date: '1987-11-29';
			 place: 'Taipei, Taiwan';
			 latitude: '25.0330';
			 longitude: '121.5654';
			 impact: 'Institutional promotion of Bajiquan';
			 narration:
				 'On November 29, 1987 the Bajiquan Committee was created under the National Martial Arts Association of the Republic of China, chaired by Liu Yunqiao to promote Bajiquan; it was reorganized in 1999 into the Bajiquan Association of the Republic of China, whose first chairman was Wang Jinzhong. (Sources: Bajiquan Association introduction https://bajiquan.org.tw/en/introduction/ ; Wikipedia Chinese, 刘云樵)';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Death of Liu Yunqiao')
			 date: '1992-01-24';
			 place: 'Cathay General Hospital, Taipei';
			 latitude: '25.0325';
			 longitude: '121.5575';
			 impact: 'The leadership of Wutan passes to Adam Hsu';
			 narration:
				 'Liu Yunqiao died on January 24, 1992 at Cathay General Hospital in Taipei at the age of about eighty three; the presidency of the Wu Tan Guoshu Promotion Center passed to Adam Hsu, who held it from 1992 to 2001, followed by Lin Zhongxi from 2002. (Sources: Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao ; Wutan association organization table https://www.wutang.tw/organization.php)';
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The Wutan presidencies after Liu Yunqiao')
			 date: '1992 - 2026';
			 place: 'Taipei, Taiwan';
			 latitude: '25.0330';
			 longitude: '121.5654';
			 context: 'From center to association';
			 narration:
				 'Adam Hsu presided the Wu Tan Guoshu Promotion Center from 1992 to 2001 and Lin Zhongxi from 2002 to 2007 after being second president of the center; the association was renamed Chinese Wu Tan Martial Arts Promotion Association in 2007, with Lin Zhongxi as chairman until 2026 and Zhang Guanghong as third chairman from 2026. (Source: Wutan association organization table https://www.wutang.tw/organization.php)';
			 addParticipant: adamHsu;
			 addParticipant: linZhongxi;
			 addParticipant: zhangGuanghong;
			 yourself)
]

{ #category : 'adding' }
LogosBook >> addWutanEpisodesOfSchools [
	"Add the dated episodes of the worldwide expansion of Wutan, one per documented school or region, with coordinates and sources."

	| suYuchang daiShizhe adamHsu masaru wong chen they guo ng tony zhangXiangsan liuYunqiao |
	suYuchang := self characterNamed: 'Su Yuchang' ifAbsent: [ ^ self ].
	daiShizhe := self characterNamed: 'Dai Shizhe' ifAbsent: [ ^ self ].
	adamHsu := self characterNamed: 'Adam Hsu' ifAbsent: [ ^ self ].
	masaru := self characterNamed: 'Masaru Oyanagi' ifAbsent: [ ^ self ].
	wong := self characterNamed: 'Kurt Wong' ifAbsent: [ ^ self ].
	chen := self characterNamed: 'Chen Changlin' ifAbsent: [ ^ self ].
	they := self characterNamed: 'They Soon Tuan' ifAbsent: [ ^ self ].
	guo := self characterNamed: 'James Guo' ifAbsent: [ ^ self ].
	ng := self characterNamed: 'Ng Choong Fah' ifAbsent: [ ^ self ].
	tony := self characterNamed: 'Tony Yang' ifAbsent: [ ^ self ].
	zhangXiangsan := self characterNamed: 'Zhang Xiangsan' ifAbsent: [ ^ self ].
	liuYunqiao := self characterNamed: 'Liu Yunqiao' ifAbsent: [ ^ self ].
	self addEpisode: ((LogosEpisode titled: 'Wutan opens in Anchorage, Alaska')
			 date: '1982';
			 place: 'Anchorage, Alaska, USA';
			 latitude: '61.1255';
			 longitude: '-149.8822';
			 context: 'Kurt Wong receives the flag of Liu Yunqiao';
			 impact: 'Wutan in the arctic north of the United States';
			 narration:
				 'Kurt Wong, disciple of Su Yu-chang since 1974 and member of Wu Tan since 1972, founded the Alaska Wutan school in 1982 upon receiving the flag from Grandmaster Liu Yunqiao; the Wu Tan Kung Fu and Tai Chi Institute teaches at 9900 Old Seward Highway in Anchorage and marks its teaching tradition from 1979. (Sources: Wutan Alaska lineage page http://wutanalaska.com/lineage-masters/ ; Wu Tan Alaska home http://wutanalaska.com/)';
			 addParticipant: wong;
			 addParticipant: liuYunqiao;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Wu Tan USA is founded in New Jersey')
			 date: '1981';
			 place: 'East Brunswick, New Jersey, USA';
			 latitude: '40.4328';
			 longitude: '-74.4119';
			 context: 'A disciple of Liu Yunqiao in the United States';
			 impact: 'The American headquarters of Wutan';
			 narration:
				 'While pursuing a doctorate in computer science, Chen Changlin, first generation disciple of Liu Yunqiao and former head of the Wutan center in Taiwan, created the Wu Tang Chinese Martial Arts Center USA in 1981; its headquarters met at the Mid-Jersey Chinese School at 18 Norton Road, East Brunswick, and later at 141 New Road, Parsippany, and its branches multiplied in Queens, New York and elsewhere. (Sources: Wu Tan USA history https://web.archive.org/web/20160304103402/http://www.wutanusa.org/intro.htm ; Wu Tan USA contacts page https://web.archive.org/web/20090129082418/http://www.wutanusa.org/contact.htm)';
			 addParticipant: chen;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The Wu Tang Center opens in Akron, Ohio')
			 date: 'circa 1981 - 1999';
			 place: 'Akron, Ohio, USA';
			 latitude: '41.0814';
			 longitude: '-81.5110';
			 context: 'Ohio, the other North American seat of the lineage';
			 narration:
				 'Tony Yang, direct disciple of Liu Yunqiao introduced by Su Yu-chang, leads the Wu Tang Center for Martial Arts in Akron, Ohio; the site of the center documents the Baji, Pigua, mantis, bagua and taiji curriculum, the Hall of Fame open tournament of nearby Canton, and other Wu Tang instructors of northeast Ohio such as doctor Robert A. Figler, and its teaching is confirmed at the Center for Body-Mind Harmony. (Sources: Wu Tang Center table of contents https://web.archive.org/web/20000302135148/http://www.wutangcenter.com/toc.html ; Wu Tang Center baji page https://web.archive.org/web/20000301150935/http://www.wutangcenter.com/baji.html ; Wutan overseas branch register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm)';
			 addParticipant: tony;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Wutan UK opens in Southampton')
			 date: '1981';
			 place: 'Southampton, England';
			 latitude: '50.9253';
			 longitude: '-1.3948';
			 context: 'The British seat of Wutan';
			 impact: 'Wutan in the United Kingdom';
			 narration:
				 'The United Kingdom branch of Wutan is recorded with its seat at 35 Saint Catherines Road, Bitterne Park, Southampton, under They Soon Tuan; the Wutan UK official site states a non-commercial policy with frozen prices since 1981, and classes in Southampton, Bournemouth, Basingstoke, Brighton and Portsmouth, with later directories listing Wutan UK centres in Bath and Brighton; no London branch appears in the sources reviewed. (Sources: Wutan overseas branch register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm ; Wutan UK official site https://web.archive.org/web/20030522074823/http://members.aol.com/sthey888/wutanofficialhomepage.html ; Malaysia Wutan directory https://web.archive.org/web/20031116135352/http://www.mywutan.com/wutan/intwutan02.htm)';
			 addParticipant: they;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Wutan Japan opens in Tokyo')
			 date: '1986';
			 place: 'Kanamecho, Toshima-ku, Tokyo';
			 latitude: '35.7304';
			 longitude: '139.7110';
			 context: 'The first Asian branch abroad';
			 impact: 'Wutan in Japan';
			 narration:
				 'Masaru Oyanagi, who had begun training at the Taipei center in 1977 after graduating at Sophia University, opened the Japan branch of Wutan in 1986; the register of overseas branches lists its seat at Kanamecho 2-11-10, Toshima-ku, Tokyo, and the Wutan Japan site later grew to classes in Tokyo, Yokohama, Chichibu, Konosu and Suwa. (Sources: Taipei Wutan profile https://www.wutan.tw/character/oyanagi.htm ; Wutan overseas branch register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm ; Wutan Japan home http://www.wutan-japan.com/)';
			 addParticipant: masaru;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Caracas: the magic dragon and the Pachimen Institute')
			 date: '1976';
			 place: 'Caracas, Venezuela';
			 latitude: '10.4806';
			 longitude: '-66.9036';
			 context: 'Wutan and Pachi Tanglang reach South America';
			 impact: 'Latin American line of the school';
			 narration:
				 'In 1976 Dai Shizhe travelled to Caracas invited by the Overseas Chinese Affairs Commission and the Chinese Chamber of Commerce, becoming chief instructor of the Shenglong Wu Guan, the Hall of the Magic Dragon, from 1976 to 1988; the same year Su Yu-chang settled in Caracas, where he taught at La Danza del Dragon and founded the Pachimen Institute, also teaching at the Central University of Venezuela. (Sources: Taipei Wutan profile of Dai Shizhe https://www.wutan.tw/character/dasuji.htm ; Wikipedia English, Su Yu-chang https://en.wikipedia.org/wiki/Su_Yu-chang ; Spanish chronicle Kung fu a lo venezolano https://www.tusanaje.org/2018/02/01/kung-fu-a-lo-venezolano/)';
			 addParticipant: daiShizhe;
			 addParticipant: suYuchang;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'Pachi Tanglang reaches Spain')
			 date: '1989';
			 place: 'Palma de Mallorca, Spain';
			 latitude: '39.5696';
			 longitude: '2.6502';
			 context: 'Europe receives the line in the Iberian peninsula';
			 narration:
				 'In 1989 Su Yu-chang relocated to Spain and founded the first European branches of his Pachi Tanglang institute in Mallorca and shortly after in Barcelona, and in 1992 he trained the special security teams of the Barcelona Olympic Games; the international list of his school points to Palma, Genova and Montuiri in Mallorca. (Sources: Wikipedia English, Su Yu-chang https://en.wikipedia.org/wiki/Su_Yu-chang ; Pachi Tanglang bio https://web.archive.org/web/20100315162524/http://www.pachitanglang.com/about/suyuchang)';
			 addParticipant: suYuchang;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The Ontario branch of Wutan in Canada')
			 date: 'circa 1990 - 2000';
			 place: 'Willowdale, Toronto, Canada';
			 latitude: '43.7764';
			 longitude: '-79.4107';
			 context: 'Wutan in Canada';
			 narration:
				 'The overseas register of Wutan lists the Ontario branch at 318 Princess Avenue, Willowdale, Toronto, under James Show-po Guo, who also keeps the Bajimen memorial site of Grandmaster Liu Yunqiao; the current association lists Wu Tan Toronto under German Alberto Acosta Urbaneja and the Yunhua school of Xi Jiajun in Richmond, British Columbia. (Sources: Wutan overseas branch register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm ; Wutan federation member list https://www.wutang.tw/wwkf.php)';
			 addParticipant: guo;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The Malaysia Wutan association of Kuala Lumpur')
			 date: '1998';
			 place: 'Cheras, Kuala Lumpur, Malaysia';
			 latitude: '3.0816';
			 longitude: '101.7323';
			 context: 'Wutan in Southeast Asia';
			 narration:
				 'The official website of the Malaysia Wutan Baji Quan Bagua Zhang Association was created on June 1, 1998 at Taman Connaught, Cheras, Kuala Lumpur, under Ng Choong Fah, and the association register records it as the Malaysia Wutan Baji Quan Association. (Sources: Malaysia Wutan site https://web.archive.org/web/20031005234510/http://www.mywutan.com/ ; Wutan federation member list https://www.wutang.tw/wwkf.php)';
			 addParticipant: ng;
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The overseas branch register of Wutan')
			 date: 'circa 1999 - 2000';
			 place: 'Taipei, Taiwan';
			 latitude: '25.0330';
			 longitude: '121.5654';
			 impact: 'Twelve documented branches of the association';
			 narration:
				 'The official register of overseas branches of the Wu Tan Kuo Shu Development Center, published on its website around 1999 and 2000, lists the Japan branch of Masaru Oyanagi in Tokyo, the Ontario branch of James Guo in Canada, the Southampton branch of They Soon Tuan in the United Kingdom, the Spain branch of Su Yu-chang, the Alaska branch of Wang Wen-Shiun, the Wu Tan research association of Ma Long at Flushing in New York, the promotion center of Charlie Chen in New Jersey, the Ohio branch of Yang Hsiao-Tung, the Cambridge branch of Kay Chi Leung in Massachusetts, the San Francisco branch of Hsu Jih, the Malaysia institute of Ng Choong Fah and the Swiss Wutan of doctor Pang Wu-Chih at Bern. (Source: Wutan overseas branch register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm)';
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The World Wu Tan Kuoshu Federation')
			 date: '2025-06-07';
			 place: 'Taipei, Taiwan';
			 latitude: '25.0330';
			 longitude: '121.5654';
			 impact: 'A worldwide federation without titles or ranks';
			 narration:
				 'On June 7, 2025 the first preparatory meeting of the World Wu Tan Kuoshu Federation took place in Taipei; the federation, a global non-profit platform formed by disciples of Liu Yunqiao without president or ranks, lists twenty domestic units in Taiwan and twenty five overseas units, from Tokyo, Seoul, Bangkok, Kuala Lumpur, Jakarta, Shenzhen and Kunshan in Asia to New Jersey and Manhattan, Alaska, Seattle, Boston, New England, Toronto, Vancouver, Los Angeles, Long Beach and San Francisco in North America, Santo Domingo in the Caribbean, Colombia and Venezuela in South America, and Denmark in Europe. (Source: Wutan federation foundation page https://www.wutang.tw/wwkf.php)';
			 yourself).
	self addEpisode: ((LogosEpisode titled: 'The styles practiced at Wutan')
			 date: '1971 - 2026';
			 place: 'Taipei, Taiwan';
			 latitude: '25.0330';
			 longitude: '121.5654';
			 context: 'The curriculum of the school';
			 narration:
				 'The program of Wutan rests on Bajiquan of short distance and explosive force, Piguazhang of long reach, the circular walking of Baguazhang, Liuhetanglang mantis, Xingyiquan, taijiquan and the weapons work of the long spear, sabre and staff; the Bajiquan association of Taipei documents the progression of Xiao Baji, Da Baji, Liu Da Kai and Baji Lianhuan within the tradition of Cangzhou. (Sources: Bajiquan Association introduction https://bajiquan.org.tw/en/introduction/ ; Pachi Tanglang styles https://web.archive.org/web/20100315162524/http://www.pachitanglang.com/about/suyuchang)';
			 yourself)
]

{ #category : 'adding' }
LogosBook >> addWutanLineageCharacters [
	"Add the lineage characters around the seed couple: the other students of Li Shuwen and the first students of Liu Yunqiao, with English biographies and sources."

	| liShuwen liuYunqiao huoDiange zhangXiangsan adamHsu linZhongxi suYuchang daiShizhe |
	liShuwen := self characterNamed: 'Li Shuwen' ifAbsent: [ ^ self ].
	liuYunqiao := self characterNamed: 'Liu Yunqiao' ifAbsent: [ ^ self ].
	huoDiange := LogosCharacter named: 'Huo Diange'.
	huoDiange
		birthDate: '1886';
		birthPlace: 'Xiaoji, Cangzhou, Hebei';
		deathDate: '1942';
		biography: '# Huo Diange

Disciple of Li Shuwen from the age of seventeen and head disciple of the Cangzhou line; the Chinese encyclopedia entry records 1886 as birth year and 1942 as death year. (Source: Wikipedia Chinese, 霍殿閣 https://zh.wikipedia.org/zh-tw/%E9%9C%8D%E6%AE%BF%E9%98%81)

Teaching instructor for the armies of Xu Lanzhou in Harbin, Changchun and Liaoyang, and from 1927 martial arts teacher and bodyguard of the last emperor Puyi, whom he also protected in Changchun during the Manchukuo years. (Source: Wikipedia Chinese, 霍殿閣)';
		addStyle: 'Bajiquan';
		addStyle: 'Liuhe Daqiang long spear';
		knowsMaster: liShuwen.
	zhangXiangsan := LogosCharacter named: 'Zhang Xiangsan'.
	zhangXiangsan
		biography: '# Zhang Xiangsan

Transmitter of Liuhetanglang, the Six Harmony Praying Mantis, in Taiwan, where he taught for more than thirty years at the New Park of Taipei; in 1966 he met Liu Yunqiao there and they recognized each other as martial brothers from the Shandong line. (Source: Taipei Wutan official biography of Liu Yunqiao https://www.wutan.tw/character/lui.htm)';
		addStyle: 'Liuhetanglang'.
	adamHsu := LogosCharacter named: 'Adam Hsu'.
	adamHsu
		birthDate: '1941-12-14';
		birthPlace: 'Nantong, Jiangsu (some sources Shanghai)';
		portraitUrl: 'https://www.wutan.tw/images/adamblue1.jpg';
		biography: '# Adam Hsu (Hsu Chi)

Born on December 14, 1941 in Nantong, Jiangsu, and settled in Taiwan from 1949; his main master was Liu Yunqiao, from whom he received Bajiquan, Piguazhang, Baguazhang and Mizongquan, and he also learned under Han Qingtang, Wei Xiaotang, Li Kunshan, Cao Lianfang and Du Yuze. (Source: Wikipedia English, Adam Hsu https://en.wikipedia.org/wiki/Adam_Hsu)

Head coach of the Wu Tan Guoshu Promotion Center in Taipei and editor-in-chief and president of the Wu Tan magazine; since 1978 he has taught in the United States, founding the Zhi-Ge Wushu School and the New Era Martial Arts Center in San Francisco and the Traditional Wushu Association in 1990. (Sources: Wikipedia English, Adam Hsu; Taipei Wutan profile https://www.wutan.tw/character/shugi.htm; Wutan Alaska lineage page http://wutanalaska.com/lineage-masters/)';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang';
		addStyle: 'Changquan';
		addStyle: 'Baguazhang';
		addStyle: 'Chen taijiquan';
		knowsMaster: liuYunqiao.
	linZhongxi := LogosCharacter named: 'Lin Zhongxi'.
	linZhongxi
		portraitUrl: 'https://www.wutan.tw/pic/lin_big.jpg';
		biography: '# Lin Zhongxi (Lin Zhong Xi)

Disciple of Liu Yunqiao in the early generations of Wutan, trained in Bajiquan, Piguazhang, Baguazhang and the long spear, and champion of Bajiquan and Piguazhan at the 2000 United States martial arts competition. (Source: Taipei Wutan profile https://www.wutan.tw/character/lin.htm)

President of the Wu Tan Guoshu Promotion Center from 2002 to 2007 and president of the association renamed Chinese Wu Tan Martial Arts Promotion Association until 2026, and president of the Wutan magazine; the association is based in Taipei. (Source: Wutan association organization table https://www.wutang.tw/organization.php)';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang';
		addStyle: 'Baguazhang';
		knowsMaster: liuYunqiao.
	suYuchang := LogosCharacter named: 'Su Yuchang'.
	suYuchang
		birthDate: '1940-06-24';
		birthPlace: 'Dongshan, Tainan, Taiwan';
		deathDate: '2019-04-29';
		deathPlace: 'La Palma, Canary Islands, Spain';
		portraitUrl: 'https://en.wikipedia.org/wiki/Special:FilePath/Su_Yu-chang_signed_Bagua_Yue.jpg';
		biography: '# Su Yu-chang

Born on June 24, 1940 in Dongshan, Tainan and died on April 29, 2019 in La Palma, Canary Islands, Spain; Taiwanese martial artist and doctor of traditional Chinese medicine, known as Lightning Fist. (Sources: Wikipedia English, Su Yu-chang https://en.wikipedia.org/wiki/Su_Yu-chang; Spanish obituary at eldiario.es https://www.eldiario.es/canariasahora/lapalmaahora/sociedad/Fallece-Palma-Yu-Chang-tradicional-acupuntura_0_894161089.html)

From 1963 a disciple of Liu Yunqiao, and also student of mantis master Chang Tekuei, Li Kunshan, Zhang Dekui, Sang Danqi and Wei Xiaotang; all-around gold medal for Taiwan at the 1968 International Martial Arts Championship of Malaysia. (Sources: Wikipedia English, Su Yu-chang; Pachi Tanglang bio https://web.archive.org/web/20100315162524/http://www.pachitanglang.com/about/suyuchang)

In 1976 he settled in Caracas, Venezuela, where he created the Pachimen Institute, and in 1989 he moved to Spain and opened the first European branches in Mallorca and Barcelona, training the security teams of the 1992 Barcelona Olympic Games. (Sources: Wikipedia English, Su Yu-chang; Pachi Tanglang bio)';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang';
		addStyle: 'Baguazhang';
		addStyle: 'Tanglangquan';
		addStyle: 'Xingyiquan';
		knowsMaster: liuYunqiao.
	daiShizhe := LogosCharacter named: 'Dai Shizhe'.
	daiShizhe
		birthDate: 'circa 1941';
		birthPlace: 'Taiwan';
		portraitUrl: 'https://www.wutan.tw/images/dasuji.jpg';
		biography: '# Dai Shizhe

Learned Taiwan Taizuquan as a child, mantis under Zhang Xiangsan from 1963, and Bajiquan, Piguazhang and Baguazhang under Liu Yunqiao from 1966, becoming disciple of both in 1968 and adding Xingyiquan under Sang Danqi in 1973. (Source: Taipei Wutan profile https://www.wutan.tw/character/dasuji.htm)

Invited to Caracas in 1976 by the Overseas Chinese Affairs Commission and the Chinese Chamber of Commerce of the Venezuelan capital, he was chief instructor of the Shenglong Wu Guan, the Hall of the Magic Dragon, in Venezuela from 1976 to 1988, and later headed the mantis association that Liu Yunqiao had presided. (Sources: Taipei Wutan profile; English Wikipedia, Su Yu-chang which records him teaching with Su at La danza del dragon https://en.wikipedia.org/wiki/Su_Yu-chang)';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang';
		addStyle: 'Baguazhang';
		addStyle: 'Tanglangquan';
		knowsMaster: liuYunqiao.
	self addCharacter: huoDiange.
	self addCharacter: zhangXiangsan.
	self addCharacter: adamHsu.
	self addCharacter: linZhongxi.
	self addCharacter: suYuchang.
	self addCharacter: daiShizhe
]

{ #category : 'adding' }
LogosBook >> addWutanResources [
	"Add the register of sources consulted for the Wutan book: encyclopedia articles in several languages, official school and association pages and archived registers, each as a resource with its reference."

	{
		(LogosResource new
			 name: 'Wikipedia English: Liu Yunqiao';
			 notes:
				 'Dates 1909 to January 24, 1992, Cangzhou origins, army career, founding of Wutan, presidential guard instruction, magazine of 1971, disciple generations';
			 sourceReference: 'https://en.wikipedia.org/wiki/Liu_Yunqiao').
		(LogosResource new
			 name: 'Wikipedia English: Li Shuwen';
			 notes:
				 'Dates 1864 to January 24, 1934, Divine Spear nickname, students; the French and Spanish versions agree with these dates';
			 sourceReference: 'https://en.wikipedia.org/wiki/Li_Shuwen').
		(LogosResource new
			 name: 'Wikipedia English: Su Yu-chang';
			 notes:
				 'June 24, 1940 at Dongshan Tainan to April 29, 2019 at La Palma; Venezuela and Spain chapters in detail with bibliography';
			 sourceReference: 'https://en.wikipedia.org/wiki/Su_Yu-chang').
		(LogosResource new
			 name: 'Wikipedia English: Adam Hsu';
			 notes:
				 'Born December 14, 1941, Nantong or Shanghai, lineage, head coach of Wutan, magazine president, American teaching since 1978';
			 sourceReference: 'https://en.wikipedia.org/wiki/Adam_Hsu').
		(LogosResource new
			 name: 'Wikipedia Chinese, simplified and traditional: 刘云樵 / 劉雲樵';
			 notes:
				 'Chinese entry with army career, 1971 founding of magazine and center, disciples of the Wu, Tan, Guang, Hui poem, visits to American and Japanese branches';
			 sourceReference: 'https://zh.wikipedia.org/wiki/%E5%88%98%E4%BA%91%E6%A8%B5').
		(LogosResource new
			 name: 'Wikipedia Chinese, traditional rendering: 李書文';
			 notes:
				 'The zh-TW rendering records 1862 to January 24, 1934, teachers, the two death accounts and the list of close disciples';
			 sourceReference: 'https://zh.wikipedia.org/zh-tw/%E6%9D%8E%E4%B9%A6%E6%96%87').
		(LogosResource new
			 name: 'Wikipedia Chinese: 霍殿閣';
			 notes: '1886 to 1942, head disciple of Li Shuwen, instructor armies of Xu Lanzhou, guard and teacher of Puyi, Manchukuo years';
			 sourceReference: 'https://zh.wikipedia.org/zh-tw/%E9%9C%8D%E6%AE%BF%E9%98%81').
		(LogosResource new
			 name: 'Wikipedia Spanish: Liu Yunqiao y Li Shuwen';
			 notes:
				 'Spanish versions with chronology of Liu, the Wutan center in Taiwan and the biographies of Li Shuwen of the Madrid line; dates of death of Liu given as January in both versions';
			 sourceReference: 'https://es.wikipedia.org/wiki/Liu_Yunqiao').
		(LogosResource new
			 name: 'Wikipedia Italian: Liu Yunqiao';
			 notes:
				 'Entry records the village Beitoucun of Cangxian, the masters Zhang Yaoting and Li Shuwen and the foundation of the Wutan Zazhi magazine';
			 sourceReference: 'https://it.wikipedia.org/wiki/Liu_Yunqiao').
		(LogosResource new
			 name: 'Wikipedia French: Li Shuwen';
			 notes: 'French version of Li Shuwen with dates 1864 to 1934 and the teachers and students lists';
			 sourceReference: 'https://fr.wikipedia.org/wiki/Li_Shuwen').
		(LogosResource new
			 name: 'Taipei Wutan official biography of Liu Yunqiao';
			 notes:
				 'Official text with lunar birth day, 1966 meeting with Zhang Xiangsan, 1971 June first issue of the Wu Tan magazine, 1973 closure and growth of the center, and the 30 years of New Park teaching of Zhang Xiangsan';
			 sourceReference: 'https://www.wutan.tw/character/lui.htm').
		(LogosResource new
			 name: 'Wutan association organization table';
			 notes:
				 'Founding July 15, 1971, generation poem with year ranges, full list of presidencies of the center and of the association 1972 to 2026, domestic and overseas group members with responsible persons including Jakarta';
			 sourceReference: 'https://www.wutang.tw/organization.php').
		(LogosResource new
			 name: 'Wutan federation member list';
			 notes:
				 'World Wu Tan Kuoshu Federation founded by disciples of Liu Yunqiao, first preparatory meeting June 7, 2025, domestic twenty and overseas twenty five members with names';
			 sourceReference: 'https://www.wutang.tw/wwkf.php').
		(LogosResource new
			 name: 'Wu Tan USA history and contacts';
			 notes:
				 'History of Wu Tang USA founded in 1981 by Chen Changlin, and the contact page with the full 2000s branch list of Taipei, Taoyuan, Tokyo, Anchorage, New Jersey, Ohio, Malaysia and Cambridge';
			 sourceReference: 'https://web.archive.org/web/20160304103402/http://www.wutanusa.org/intro.htm').
		(LogosResource new
			 name: 'Wutan overseas branch register';
			 notes:
				 'Official register of around 2000 with presidents and addresses of the branches of Japan, Ontario, Southampton United Kingdom, Spain, Alaska, New York, New Jersey, Ohio, Cambridge, San Francisco, Malaysia and Switzerland';
			 sourceReference: 'https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm').
		(LogosResource new
			 name: 'Malaysia Wutan international directory';
			 notes:
				 'Directory of 2003 linking WuTang USA, Wutan International UK headquarters, Wutan UK in Bath, Wutan Brighton, Gojukan Wutan Switzerland, New York Wu Tang and Alaska';
			 sourceReference: 'https://web.archive.org/web/20031116140207/http://www.mywutan.com/wutan/intwutan01.htm').
		(LogosResource new
			 name: 'Wu Tan Alaska website';
			 notes:
				 'Establishment of 1979 in Anchorage, lineage of Kurt Wong with entry to Wu Tan in 1972 and Alaska founding of 1982, instructors, the World Wu Tan Kuoshu Federation membership and the memorial pages of Su Yu-chang and Lu Chang-Guei';
			 sourceReference: 'http://wutanalaska.com/lineage-masters/').
		(LogosResource new
			 name: 'Wutan Japan website';
			 notes: 'History of Liu Yunqiao used by the Japanese branch, and class centers of Tokyo, Yokohama, Chichibu, Konosu and Suwa';
			 sourceReference: 'http://www.wutan-japan.com/contents/ryakureki.html').
		(LogosResource new
			 name: 'Pachi Tanglang biography and links';
			 notes:
				 'Bio of Su Yu-chang with Venezuela 1978 and Spain 1989 branches, and links page of Mallorca, Netherlands, Japan Nagoya, Venezuela Caracas and Merida, Taiwan Kaohsiung, plus Wu Tang centers of Ohio, Canada, Alaska and California';
			 sourceReference: 'https://web.archive.org/web/20100315162524/http://www.pachitanglang.com/about/suyuchang').
		(LogosResource new
			 name: 'Bajiquan Association introduction';
			 notes:
				 'History of the Bajiquan Committee created November 29, 1987 under Liu Yunqiao and reorganized November 7, 1999 into the association, with its chairmen; the page also records the Cangzhou roots and the Li Shuwen line';
			 sourceReference: 'https://bajiquan.org.tw/en/introduction/').
		(LogosResource new
			 name: 'Spanish obituary of Su Yu-chang';
			 notes:
				 'Obituary in Spanish at eldiario.es recording his death at La Palma in April 2019; cited by the English encyclopedia entry';
			 sourceReference:
				 'https://www.eldiario.es/canariasahora/lapalmaahora/sociedad/Fallece-Palma-Yu-Chang-tradicional-acupuntura_0_894161089.html').
		(LogosResource new
			 name: 'Kung fu a lo venezolano';
			 notes:
				 'Spanish chronicle of 2018 at Tusanaje about the teaching of Su Yu-chang and Dai Shizhe in Venezuela and the Pachimen Institute';
			 sourceReference: 'https://www.tusanaje.org/2018/02/01/kung-fu-a-lo-venezolano/').
		(LogosResource new
			 name: 'Wu Tang Center for Martial Arts, Ohio';
			 notes:
				 'Table of contents page locating the center of Tony Yang at Akron, the Baji Pigua curriculum and the annual Canton tournament';
			 sourceReference: 'https://web.archive.org/web/20000302135148/http://www.wutangcenter.com/toc.html').
		(LogosResource new
			 name: 'Wutan UK official homepage';
			 notes:
				 'Non-commercial Wutan organization of the United Kingdom with prices frozen since 1981 and classes at Southampton, Bournemouth, Basingstoke, Brighton and Portsmouth, webmaster Soon Tuan They';
			 sourceReference: 'https://web.archive.org/web/20030522074823/http://members.aol.com/sthey888/wutanofficialhomepage.html').
		(LogosResource new
			 name: 'Geocities mirror of Wutan Taiwan';
			 notes: 'Mirror of the Wu Tan Kuo Shu Development Center pages including the English list of branches and profiles';
			 sourceReference: 'https://www.oocities.org/Colosseum/Bleachers/2630/').
		(LogosResource new
			 name: 'Wikipedia English: Bajiquan';
			 notes:
				 'Style entry used for the names of the forms and of the curriculum, with versions in Chinese, Spanish, Italian and French';
			 sourceReference: 'https://en.wikipedia.org/wiki/Bajiquan') } do: [ :eachSource | self addResource: eachSource ].
	^ self
]

{ #category : 'adding' }
LogosBook >> addWutanSchoolMasters [
	"Add the masters of the Wutan schools of the world, from the official registers of the association and of the branch websites, with English biographies and sources."

	| liuYunqiao suYuchang liShuwen huoDiange masaru wong chen lu guo they mei rivero lianto zhangGuanghong paolo phunsak ahn ng tony john jason xi yuChang yunys yuri |
	liuYunqiao := self characterNamed: 'Liu Yunqiao' ifAbsent: [ ^ self ].
	suYuchang := self characterNamed: 'Su Yuchang' ifAbsent: [ ^ self ].
	liShuwen := self characterNamed: 'Li Shuwen' ifAbsent: [ ^ self ].
	huoDiange := self characterNamed: 'Huo Diange' ifAbsent: [ ^ self ].
	masaru := LogosCharacter named: 'Masaru Oyanagi'.
	masaru
		birthDate: '1955';
		birthPlace: 'Tokyo, Japan';
		portraitUrl: 'https://www.wutan.tw/pic/oyanagi_0001.jpg';
		biography: '# Masaru Oyanagi (Oyanagi Masaru)

Born in Tokyo in 1955 and graduated at Sophia University in 1977; in the same year 1977 he began his training at the Wu Tan Guoshu Promotion Center of Taipei and in 1986 he opened the Japan branch of Wutan in Tokyo. (Source: Taipei Wutan profile https://www.wutan.tw/character/oyanagi.htm)

He signs the branch register of Wutan as president of the Japan branch at Kanamecho, Toshima-ku, Tokyo, and today leads Wu Tan Tokyo within the World Wu Tan Kuoshu Federation. (Sources: Wutan overseas branch register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm ; Wutan federation member list https://www.wutang.tw/wwkf.php)';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang';
		addStyle: 'Baguazhang';
		knowsMaster: liuYunqiao.
	wong := LogosCharacter named: 'Kurt Wong'.
	wong
		birthPlace: 'Taiwan';
		biography: '# Kurt Wong (Wang Wen-Shun)

Entered Wu Tan in 1972 in Taiwan, became disciple of Su Yu-chang in 1974, and was youth goodwill ambassador in 1976; in 1982 he founded the Alaska Wutan school after receiving the flag from Grandmaster Liu Yunqiao. (Source: Wutan Alaska lineage page http://wutanalaska.com/lineage-masters/)

He teaches the full Wu Tan system in Anchorage, Alaska, and his Wutan Alaska is recorded as a member of the World Wu Tan Kuoshu Federation with him as responsible person. (Sources: Wu Tan Alaska home http://wutanalaska.com/ ; Wutan federation member list https://www.wutang.tw/wwkf.php)';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang';
		addStyle: 'Baguazhang';
		addStyle: 'Xingyiquan';
		addStyle: 'Tanglangquan';
		knowsMaster: suYuchang.
	chen := LogosCharacter named: 'Chen Changlin'.
	chen
		deathDate: 'not documented online (posthumous tribute at Wu Tan USA)';
		portraitUrl: 'https://web.archive.org/web/20160307063428/http://www.wutanusa.org/images/intro_mchen.jpg';
		biography: '# Chen Changlin (Charlie Chen)

First generation disciple of Liu Yunqiao who ran the Wutan center in Taiwan for years; in 1981 he founded the Wu Tan Chinese Martial Arts Center USA in New Jersey, and the Wu Tan USA headquarters at that time met at the Mid-Jersey Chinese School in East Brunswick and later at Parsippany. (Sources: Wu Tan USA history https://web.archive.org/web/20160304103402/http://www.wutanusa.org/intro.htm ; Wu Tan USA contacts https://web.archive.org/web/20090129082418/http://www.wutanusa.org/contact.htm)

The Wu Tan USA website keeps a tribute page to Master Chen; the sources consulted do not record the date of his death. (Source: Wu Tan USA home with Remember Master Chen https://web.archive.org/web/20141228165745/http://wutanusa.org/home.htm)';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang';
		knowsMaster: liuYunqiao.
	lu := LogosCharacter named: 'Lu Chang-Guei'.
	lu
		deathDate: 'not documented online (Wutan Alaska memorial page)';
		biography: '# Lu Chang-Guei

Head of the Wu Tan Martial Arts Development Center of Daxi, Taoyuan, in Taiwan, recorded in the Wutan branch contacts with address at Minchuan East Road, and remembered by Wutan Alaska as the nominating shifu of the first disciples of Kurt Wong and as a regular visitor to Alaska. (Sources: Wu Tan USA contacts https://web.archive.org/web/20090129082418/http://www.wutanusa.org/contact.htm ; Wutan Alaska memorial page http://wutanalaska.com/in-memoriam/)';
		addStyle: 'Bajiquan';
		addStyle: 'Liuhe Daqiang long spear';
		knowsMaster: liuYunqiao.
	guo := LogosCharacter named: 'James Guo'.
	guo
		biography: '# James Guo (Guo Xiaobo)

Head of the Ontario branch of Wutan at Willowdale, Toronto, recorded in the overseas register of the association, and keeper of the Bajimen and of the Jifeng Martial Art Club created in memory of Grandmaster Liu Yunqiao. (Sources: Wutan overseas branch register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm ; Wikipedia English, Liu Yunqiao disciple lists https://en.wikipedia.org/wiki/Liu_Yunqiao)';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang';
		knowsMaster: liuYunqiao.
	they := LogosCharacter named: 'They Soon Tuan'.
	they
		biography: '# They Soon Tuan (Dai Shuen-Chuan)

Head of the United Kingdom branch of Wutan, recorded with its seat at Bitterne Park, Southampton, and of the Wutan UK official website that states a non-commercial policy with frozen prices since 1981, with classes in Southampton, Bournemouth, Basingstoke, Brighton and Portsmouth. (Sources: Wutan overseas branch register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm ; Wutan UK official site https://web.archive.org/web/20030522074823/http://members.aol.com/sthey888/wutanofficialhomepage.html)';
		addStyle: 'Taijiquan';
		addStyle: 'Kung fu of the Wu Tan system';
		knowsMaster: liShuwen.
	mei := LogosCharacter named: 'Vincent Mei'.
	mei
		biography: '# Vincent Mei (Mei Yaozhong)

Responsible person of Wu Tan USA New Jersey and Manhattan in the member lists of the Chinese Wu Tan Martial Arts Promotion Association. (Sources: Wutan association organization page https://www.wutang.tw/organization.php ; Wutan federation member list https://www.wutang.tw/wwkf.php)';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang'.
	rivero := LogosCharacter named: 'Willy Rivero'.
	rivero
		biography: '# Willy Rivero

Responsible person of Wu Tan Venezuela with seat in Caracas, recorded in the overseas member list of the Chinese Wu Tan Martial Arts Promotion Association. (Source: Wutan association organization page https://www.wutang.tw/organization.php)';
		addStyle: 'Bajiquan';
		addStyle: 'Tanglangquan'.
	lianto := LogosCharacter named: 'Andy Lianto'.
	lianto
		biography: '# Andy Lianto (Li Peizheng)

Responsible person of WuTang Jakarta, the Wutan group of Indonesia, in the overseas group members of the association. (Source: Wutan association organization page, overseas group members https://www.wutang.tw/organization.php)';
		addStyle: 'Bajiquan';
		addStyle: 'Baguazhang'.
	zhangGuanghong := LogosCharacter named: 'Zhang Guanghong'.
	zhangGuanghong
		portraitUrl: 'https://www.wutan.tw/pic/copycoach2.jpg';
		biography: '# Zhang Guanghong

Current chairman of the Chinese Wu Tan Martial Arts Promotion Association since 2026, instructor of the Taipei Wutan together with Lin Zhongxi, teacher of guoshu at Shih Hsin University, national level A coach and referee, and author of instructional videos of Bajiquan and the Kunwu sword. (Sources: Wutan association organization table https://www.wutang.tw/organization.php ; Taipei Wutan profile https://www.wutan.tw/character/chang.htm)';
		addStyle: 'Bajiquan';
		addStyle: 'Kunwu jian sword';
		knowsMaster: liuYunqiao.
	paolo := LogosCharacter named: 'Paolo Castaneda'.
	paolo
		biography: '# Paolo Castaneda (Guo Baoluo)

Disciple of Kurt Wong in Alaska, where he was webmaster of the original Wu Tan Alaska site, and responsible person of Wu-Tan Denmark with seat at Koge. (Sources: Wu Tan Alaska home archive https://www.oocities.org/tokyo/dojo/2457/wutanhp.html ; Wutan association organization page https://www.wutang.tw/organization.php)';
		addStyle: 'Bajiquan'.
	phunsak := LogosCharacter named: 'Phunsak Thiennviboon'.
	phunsak
		biography: '# Phunsak Thiennviboon (Lin Hongluan)

Responsible person of Wu Tan Bangkok, recorded in both the federation member list and the overseas group members of the association. (Sources: Wutan federation member list https://www.wutang.tw/wwkf.php ; Wutan association organization page https://www.wutang.tw/organization.php)';
		addStyle: 'Bajiquan'.
	ahn := LogosCharacter named: 'Ahn Sung-Ho'.
	ahn
		biography: '# Ahn Sung-Ho

Responsible person of Seoul Wutan, recorded in the overseas member list of the World Wu Tan Kuoshu Federation. (Source: Wutan federation member list https://www.wutang.tw/wwkf.php)';
		addStyle: 'Bajiquan'.
	ng := LogosCharacter named: 'Ng Choong Fah'.
	ng
		biography: '# Ng Choong Fah

Head of the Malaysia Wu Tan Baji Quan Bagua Zhang Association at Taman Connaught, Cheras, Kuala Lumpur, whose official website was created on June 1, 1998, and recorded as Wu Tan Chinese Martial Art Research Institute in the overseas register. (Sources: Malaysia Wutan site https://web.archive.org/web/20031005234510/http://www.mywutan.com/ ; Wutan overseas branch register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm)';
		addStyle: 'Bajiquan';
		addStyle: 'Baguazhang'.
	tony := LogosCharacter named: 'Tony Yang'.
	tony
		biography: '# Tony Yang (Yang Shu-Ton)

Direct disciple of Liu Yunqiao, introduced by Su Yu-chang, and head of the Wu Tang Center for Martial Arts in Akron, Ohio, host of the Hall of Fame Open International Martial Arts Tournament of Canton, Ohio, and also recorded as master of the Center for Body-Mind Harmony in Ohio. (Sources: Wu Tang Center table of contents https://web.archive.org/web/20000302135148/http://www.wutangcenter.com/toc.html ; Pachi Tanglang links https://web.archive.org/web/20030412195244/http://www.pachitanglang.com/links/index.htm ; Wu Tan USA contacts https://web.archive.org/web/20090129082418/http://www.wutanusa.org/contact.htm)';
		addStyle: 'Bajiquan';
		addStyle: 'Piguazhang';
		addStyle: 'Tanglangquan';
		addStyle: 'Baguazhang';
		addStyle: 'Taijiquan';
		knowsMaster: liuYunqiao.
	john := LogosCharacter named: 'John Hum'.
	john
		biography: '# John Hum

Sifu of the Wu Tang Martial Arts Association branch in Canada, with classes in Ottawa and Montreal, recorded in the links of the Pachi Tanglang circle. (Source: Pachi Tanglang links, Wu Tang Canada https://web.archive.org/web/20030412195244/http://www.pachitanglang.com/links/index.htm)';
		addStyle: 'Bajiquan'.
	jason := LogosCharacter named: 'Jason Tsou'.
	jason
		biography: '# Jason Tsou

Sifu of the Chi Kung International school in Monterey Park, California, recorded among the peers and disciples of the Pachi Tanglang circle and linked from the international Wutan directories. (Sources: Pachi Tanglang links https://web.archive.org/web/20030412195244/http://www.pachitanglang.com/links/index.htm ; Malaysia Wutan directory https://web.archive.org/web/20031116135352/http://www.mywutan.com/wutan/intwutan02.htm)';
		addStyle: 'Bajiquan';
		addStyle: 'Chi kung'.
	xi := LogosCharacter named: 'Xi Jiajun'.
	xi
		portraitUrl: 'https://www.wutan.tw/images/seajagin1.jpg';
		biography: '# Xi Jiajun

Wutan disciple who helped to print and distribute the Wu Tan magazine, became disciple of Liu Yunqiao, and moved to Canada as head coach of the Yunhua Wushu School, the cloud flower school of Richmond, in British Columbia, which is today recorded as an overseas member of the association. (Sources: Taipei Wutan profile https://www.wutan.tw/character/shijugin.htm ; Wutan federation member list https://www.wutang.tw/wwkf.php)';
		addStyle: 'Bajiquan';
		knowsMaster: liuYunqiao.
	yuChang := LogosCharacter named: 'Yu Hong Chang'.
	yuChang
		biography: '# Yu Hong Chang

Responsible person of Shen Long Wu Tan in Caracas, the magic dragon school that continues the Venezuelan teaching line of Dai Shizhe and Su Yu-chang. (Sources: Wutan association organization page https://www.wutang.tw/organization.php ; Wikipedia English, Su Yu-chang https://en.wikipedia.org/wiki/Su_Yu-chang)';
		addStyle: 'Bajiquan';
		addStyle: 'Tanglangquan'.
	yunys := LogosCharacter named: 'Yunys Zapata'.
	yunys
		biography: '# Yunys Zapata

Responsible person of the Wu Tan Shaolin Kung Fu school La Danza del Dragon in Caracas, the school where Dai Shizhe and Su Yu-chang taught after their arrival to Venezuela. (Sources: Wutan association organization page https://www.wutang.tw/organization.php ; Wikipedia English, Su Yu-chang https://en.wikipedia.org/wiki/Su_Yu-chang)';
		addStyle: 'Shaolin kung fu'.
	yuri := LogosCharacter named: 'Yuri Jimenez'.
	yuri
		biography: '# Yuri Jimenez

Responsible person of the Yun Hai Wu Tang Association of Venezuela, related to the Yun Hai Wutan of Dai Shizhe in Taiwan. (Source: Wutan association organization page https://www.wutang.tw/organization.php)';
		addStyle: 'Bajiquan'.
	self addCharacter: masaru.
	self addCharacter: wong.
	self addCharacter: chen.
	self addCharacter: lu.
	self addCharacter: guo.
	self addCharacter: they.
	self addCharacter: mei.
	self addCharacter: rivero.
	self addCharacter: lianto.
	self addCharacter: zhangGuanghong.
	self addCharacter: paolo.
	self addCharacter: phunsak.
	self addCharacter: ahn.
	self addCharacter: ng.
	self addCharacter: tony.
	self addCharacter: john.
	self addCharacter: jason.
	self addCharacter: xi.
	self addCharacter: yuChang.
	self addCharacter: yunys.
	self addCharacter: yuri
]

{ #category : 'adding' }
LogosBook >> addWutanSchoolsPart [
	"Add the part documenting every Wutan school of the world traced in the sources, one region per chapter, with addresses, coordinates, map links and sources."

	| part |
	part := LogosPart new title: 'Part two: the schools of Wutan around the world'.
	part addChapter: (LogosChapter new
			 title: 'The schools in Taiwan';
			 text: '# The schools in Taiwan

'
				 ,
					 'The mother school is the Taipei Wutan, the Wu Tan Guoshu Promotion Center at Taipei, which the branch contacts of the 2000s place at 4F, 77-1 Jilin Road, Taipei, under Lin Zhongxi, and which the association today runs together with Zhang Guanghong. Coordinates 25.0628, 121.5490. Map: https://www.google.com/maps/search/?api=1&query=25.0628,121.5490 (Sources: Wu Tan USA contacts https://web.archive.org/web/20090129082418/http://www.wutanusa.org/contact.htm ; Wutan association organization table https://www.wutang.tw/organization.php)

'
				 ,
					 'New Taipei: the association records the New Taipei Wutan under Jiang Zhitai, the Linkou branch of Wutan under Yang Qingfu, and the Yun Hai Wutan with dojos at Shilin and Danshui of Taipei under the line of Dai Shizhe. Coordinates of New Taipei 25.0120, 121.4650. Map: https://www.google.com/maps/search/?api=1&query=25.0120,121.4650 (Source: Wutan association organization table https://www.wutang.tw/organization.php)

'
				 ,
					 'Taoyuan: the Wu Tan Martial Arts Development Center of Lu Chang-Guei at Daxi, with address recorded at 4F, 9 Minchuan East Road, Dasi, Taoyuan. Coordinates of Daxi, Taoyuan 24.8832, 121.2889. Map: https://www.google.com/maps/search/?api=1&query=24.8832,121.2889 (Sources: Wu Tan USA contacts https://web.archive.org/web/20090129082418/http://www.wutanusa.org/contact.htm ; Wutan Alaska memorial http://wutanalaska.com/in-memoriam/)

'
				 ,
					 'Central Taiwan: the association lists the Dongshi Wutan under Zheng Shaokang and the Yun Hai Wutan Taichung dojo, the Chengyun martial school of Wu Jinzheng, at Taichung. Coordinates of Taichung 24.1477, 120.6736. Map: https://www.google.com/maps/search/?api=1&query=24.1477,120.6736 (Sources: Wutan association organization table https://www.wutang.tw/organization.php ; Wutan federation member list https://www.wutang.tw/wwkf.php)

'
				 ,
					 'Southern Taiwan: the Chiayi Wutan under Lin Deyu and, at Kaohsiung, the Kaohsiung Baji Mantis martial arts promotion association under Rao Zongrong together with the traditional Kaohsiung branch of Pachi Tanglang. Coordinates of Chiayi 23.4800, 120.4491; of Kaohsiung 22.6273, 120.3014. Maps: https://www.google.com/maps/search/?api=1&query=23.4800,120.4491 and https://www.google.com/maps/search/?api=1&query=22.6273,120.3014 (Sources: Wutan association organization table https://www.wutang.tw/organization.php ; Pachi Tanglang bio https://web.archive.org/web/20100315162524/http://www.pachitanglang.com/about/suyuchang)

'
				 ,
					 'Eastern Taiwan: the Hualien Wutan under Chen Guanyou, with course information on the association site. Coordinates of Hualien 23.9910, 121.6015. Map: https://www.google.com/maps/search/?api=1&query=23.9910,121.6015 (Source: Wutan association organization table https://www.wutang.tw/organization.php)').
	part addChapter: (LogosChapter new
			 title: 'The schools in the United States';
			 text: '# The schools in the United States

'
				 ,
					 'New Jersey and Manhattan: Wu Tan USA, founded in 1981 by Chen Changlin, with headquarters recorded at the Mid-Jersey Chinese School, 18 Norton Road, East Brunswick, and at 141 New Road, Parsippany; today the association lists the Wu Tan USA New Jersey and Manhattan under Vincent Mei. Coordinates of East Brunswick 40.4328, -74.4119; of Parsippany 40.8604, -74.4210. Maps: https://www.google.com/maps/search/?api=1&query=40.4328,-74.4119 and https://www.google.com/maps/search/?api=1&query=40.8604,-74.4210 (Sources: Wu Tan USA history https://web.archive.org/web/20160304103402/http://www.wutanusa.org/intro.htm ; Wu Tan USA contacts https://web.archive.org/web/20090129082418/http://www.wutanusa.org/contact.htm ; Wutan federation member list https://www.wutang.tw/wwkf.php)

'
				 ,
					 'Alaska: the Wu Tan Kung Fu and Tai Chi Institute of Kurt Wong at 9900 Old Seward Highway, suite 7, Anchorage, AK 99515, telephone 907 444 5950; its sifus include Kevin Walle, Emily Walle, Jacob Carpenter, Nick Lynch, Krystal Cosgriff and Derek Delgado, and the older register also lists an Alaska branch of Wang Wen-Shiun. Coordinates 61.1255, -149.8822. Map: https://www.google.com/maps/search/?api=1&query=61.1255,-149.8822 (Sources: Wu Tan Alaska home http://wutanalaska.com/ ; Wu Tan USA contacts; Wutan overseas register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm)

'
				 ,
					 'Ohio: the Wu Tang Center for Martial Arts of Tony Yang at Akron, with other northeast Ohio Wu Tang instructors such as doctor Robert A. Figler, and the Center for Body-Mind Harmony of Yang Hsiao-Tung in Ohio, host of the Hall of Fame tournament of Canton. Coordinates of Akron 41.0814, -81.5110. Map: https://www.google.com/maps/search/?api=1&query=41.0814,-81.5110 (Sources: Wu Tang Center table of contents https://web.archive.org/web/20000302135148/http://www.wutangcenter.com/toc.html ; Wu Tan USA contacts; Pachi Tanglang links)

'
				 ,
					 'New York: the register of around 2000 lists the Wu Tan Chinese Martial Art Research Association of Ma Long at 147-30 41st Avenue, second floor, Flushing, Queens, and the Wutan USA Queens branch held its first advancement examination in December 2009; the current federation lists Wu Tan USA New Jersey and Manhattan under Vincent Mei. Coordinates of Flushing 40.7596, -73.8302. Map: https://www.google.com/maps/search/?api=1&query=40.7596,-73.8302 (Sources: Wutan overseas register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm ; Wu Tan USA home https://web.archive.org/web/20141228165745/http://wutanusa.org/home.htm ; Wutan federation member list)

'
				 ,
					 'California: the San Francisco branch of Hsu Jih is on the official register, Adam Hsu teaches through the Zhi-Ge Wushu School and the New Era Martial Arts Center in San Francisco and writes from Cupertino; Jason Tsou leads Chi Kung International at Monterey Park, the Yunhua school lists a Los Angeles branch under Jon King, and the kung fu club of the California State University at Long Beach under Henry Yeh is a federation member. Coordinates of San Francisco 37.7749, -122.4194; of Monterey Park 34.0580, -118.1220; of Long Beach 33.7701, -118.1937. Maps: https://www.google.com/maps/search/?api=1&query=37.7749,-122.4194 , https://www.google.com/maps/search/?api=1&query=34.0580,-118.1220 , https://www.google.com/maps/search/?api=1&query=33.7701,-118.1937 (Sources: Wutan overseas register; Wikipedia English, Adam Hsu https://en.wikipedia.org/wiki/Adam_Hsu ; Pachi Tanglang links; Wutan federation member list)

'
				 ,
					 'Other states: the federation lists Wutan Seattle under Viet Le, Wu-Tan Boston under Jorge Perez and the Wutan New England center under Luis Mendez; the Cambridge branch of the early register sat at 197 Green Street, third floor, Cambridge, Massachusetts, under Kay Chi Leung. Coordinates of Boston 42.3601, -71.0589. Map: https://www.google.com/maps/search/?api=1&query=42.3601,-71.0589 (Sources: Wutan federation member list https://www.wutang.tw/wwkf.php ; Wutan overseas register)').
	part addChapter: (LogosChapter new
			 title: 'The schools in Canada';
			 text: '# The schools in Canada

'
				 ,
					 'Toronto and Ottawa: the early register lists the Ontario branch of the Wutan Kuo Shu Development Center at 318 Princess Avenue, Willowdale, Toronto, under James Show-po Guo; John Hum leads the Wu Tang Martial Arts Association branch with classes in Ottawa and Montreal, and the Jifeng Martial Art Club of Canada was created in memory of Liu Yunqiao. Coordinates of Toronto 43.6532, -79.3832; of Ottawa 45.4215, -75.6972. Maps: https://www.google.com/maps/search/?api=1&query=43.6532,-79.3832 and https://www.google.com/maps/search/?api=1&query=45.4215,-75.6972 (Sources: Wutan overseas register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm ; Pachi Tanglang links https://web.archive.org/web/20030412195244/http://www.pachitanglang.com/links/index.htm)

'
				 ,
					 'British Columbia: Xi Jiajun of the Wu Tan magazine was head coach of the Yunhua Wushu School at Richmond, and the current federation lists the Yunhua school of Vancouver under Jackie Wu. Coordinates of Vancouver 49.2827, -123.1207. Map: https://www.google.com/maps/search/?api=1&query=49.2827,-123.1207 (Sources: Taipei Wutan profile https://www.wutan.tw/character/shijugin.htm ; Wutan federation member list https://www.wutang.tw/wwkf.php)').
	part addChapter: (LogosChapter new
			 title: 'The school in the United Kingdom';
			 text: '# The school in the United Kingdom

'
				 ,
					 'The United Kingdom seat recorded for Wutan is Southampton, not London: the overseas register lists the Southampton branch at 35 Saint Catherines Road, Bitterne Park, Southampton, SO18, under They Soon Tuan, and the Wutan UK official homepage presents the organization with frozen prices since 1981 and classes in Southampton, Bournemouth, Basingstoke, Brighton and Portsmouth. Coordinates 50.9253, -1.3948. Map: https://www.google.com/maps/search/?api=1&query=50.9253,-1.3948 (Sources: Wutan overseas register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm ; Wutan UK official site https://web.archive.org/web/20030522074823/http://members.aol.com/sthey888/wutanofficialhomepage.html)

'
				 ,
					 'The directories of 2003 also list Wutan UK in Bath at wutan-bath.org.uk, Wutan Brighton at wutanbrighton.com and the headquarters of Wutan International UK at wutan-martialarts.co.uk. Coordinates of Bath 51.3811, -2.3590. Map: https://www.google.com/maps/search/?api=1&query=51.3811,-2.3590 (Source: Malaysia Wutan directory https://web.archive.org/web/20031116135352/http://www.mywutan.com/wutan/intwutan02.htm). The Pachi Tanglang school of Su Yu-chang also maintains United Kingdom branches, according to its biography. (Source: Wikipedia English, Su Yu-chang https://en.wikipedia.org/wiki/Su_Yu-chang)').
	part addChapter: (LogosChapter new
			 title: 'The schools in Europe';
			 text: '# The schools in Europe

'
				 ,
					 'Spain: Su Yu-chang moved to Spain in 1989, opened branches of Pachi Tanglang in Palma de Mallorca, with classes at Palma, Genova and Montuiri, and in Barcelona, and trained the Olympic security teams of 1992; the Spanish site of his school lives on as the Centro Pachi Tanglang. Coordinates of Palma 39.5696, 2.6502; of Barcelona 41.3874, 2.1686. Maps: https://www.google.com/maps/search/?api=1&query=39.5696,2.6502 and https://www.google.com/maps/search/?api=1&query=41.3874,2.1686 (Sources: Wikipedia English, Su Yu-chang https://en.wikipedia.org/wiki/Su_Yu-chang ; Pachi Tanglang bio and links)

'
				 ,
					 'Switzerland: the register lists the Swiss Wutan of doctor Pang Wu-Chih at Bern, and the 2003 directory links the Gojukan Wutan at gojukan.ch. Coordinates of Bern 46.9480, 7.4474. Map: https://www.google.com/maps/search/?api=1&query=46.9480,7.4474 (Sources: Wutan overseas register https://www.reocities.com/Colosseum/Bleachers/2630/eoversea.htm ; Malaysia Wutan directory)

'
				 ,
					 'Denmark: the federation lists Wu-Tan Denmark at Koge under Paolo Reyes Castaneda, a disciple of Kurt Wong who came from the Alaska school. Coordinates of Koge 55.4581, 12.1821. Map: https://www.google.com/maps/search/?api=1&query=55.4581,12.1821 (Sources: Wutan federation member list https://www.wutang.tw/wwkf.php ; Wu Tan Alaska home archive https://www.oocities.org/tokyo/dojo/2457/wutanhp.html)

'
				 ,
					 'The Netherlands, Norway, and Italy and France: the biography of Su Yu-chang records Pachi Tanglang branches in the Netherlands, with weekly classes at Gouda, Woerden and Utrecht, and in Norway, and the Italian and French encyclopedias carry the martial tradition in their own languages, but no Wutan or Pachi Tanglang school in Italy or France appears in the sources reviewed. Coordinates of Utrecht 52.0907, 5.1214. Map: https://www.google.com/maps/search/?api=1&query=52.0907,5.1214 (Sources: Wikipedia English, Su Yu-chang; Pachi Tanglang links; Wikipedia Italian, Bajiquan https://it.wikipedia.org/wiki/B%C4%81j%C3%ADqu%C3%A1n ; Wikipedia French, Baji quan https://fr.wikipedia.org/wiki/Baji_quan)').
	part addChapter: (LogosChapter new
			 title: 'The schools in Asia';
			 text: '# The schools in Asia

'
				 ,
					 'Japan: the Tokyo branch of Wutan at Kanamecho, Toshima-ku, was opened in 1986 by Masaru Oyanagi, and the Wutan Japan network of his school today documents classes in Tokyo, Yokohama, Chichibu, Konosu and Suwa; Nagoya is documented as a Pachi Tanglang city. Coordinates of Tokyo 35.7304, 139.7110; of Nagoya 35.1815, 136.9066. Maps: https://www.google.com/maps/search/?api=1&query=35.7304,139.7110 and https://www.google.com/maps/search/?api=1&query=35.1815,136.9066 (Sources: Taipei Wutan profile https://www.wutan.tw/character/oyanagi.htm ; Wutan Japan home http://www.wutan-japan.com/ ; Pachi Tanglang links)

'
				 ,
					 'Indonesia: the association lists WuTang Jakarta under Andy Lianto among its overseas group members, which is the documented Wutan group of Indonesia. Coordinates of Jakarta -6.2088, 106.8456. Map: https://www.google.com/maps/search/?api=1&query=-6.2088,106.8456 (Source: Wutan association organization page https://www.wutang.tw/organization.php)

'
				 ,
					 'Korea and Thailand: the federation lists Seoul Wutan under Ahn Sung-Ho and Wu Tan Bangkok under Phunsak Thiennviboon. Coordinates of Seoul 37.5665, 126.9780; of Bangkok 13.7563, 100.5018. Maps: https://www.google.com/maps/search/?api=1&query=37.5665,126.9780 and https://www.google.com/maps/search/?api=1&query=13.7563,100.5018 (Source: Wutan federation member list https://www.wutang.tw/wwkf.php)

'
				 ,
					 'Malaysia and China: the Malaysia Wutan Baji Quan Bagua Zhang Association of Ng Choong Fah has met at Taman Connaught, Cheras, Kuala Lumpur, since its website of June 1, 1998, and the federation adds the Shenzhen Wutan of Yang Bosheng and the Kunshan group of the Yun Hai Wutan. Coordinates of Kuala Lumpur 3.0816, 101.7323; of Shenzhen 22.5431, 114.0579; of Kunshan 31.3846, 120.9529. Maps: https://www.google.com/maps/search/?api=1&query=3.0816,101.7323 , https://www.google.com/maps/search/?api=1&query=22.5431,114.0579 , https://www.google.com/maps/search/?api=1&query=31.3846,120.9529 (Sources: Malaysia Wutan site https://web.archive.org/web/20031005234510/http://www.mywutan.com/ ; Wutan federation member list https://www.wutang.tw/wwkf.php)

'
				 ,
					 'The Philippines: Liu Yunqiao opened classes of taijiquan, Baguazhang and the Kunwu sword in Manila in 1970. Coordinates of Manila 14.5995, 120.9842. Map: https://www.google.com/maps/search/?api=1&query=14.5995,120.9842 (Source: Taipei Wutan official biography https://www.wutan.tw/character/lui.htm)').
	part addChapter: (LogosChapter new
			 title: 'The schools in Latin America and the Caribbean';
			 text: '# The schools in Latin America and the Caribbean

'
				 ,
					 'Venezuela: Caracas concentrates four documented Wutan groups of the association, Wu Tan Venezuela under Willy Rivero, Shen Long Wu Tan under Yu Hong Chang, the Wu Tan Shaolin Kung Fu school La Danza del Dragon under Yunys Zapata, and the Yun Hai Wu Tang Association of Venezuela under Yuri Jimenez; a group in Merida was also recorded in the Pachi Tanglang lists. Coordinates of Caracas 10.4806, -66.9036. Map: https://www.google.com/maps/search/?api=1&query=10.4806,-66.9036 (Sources: Wutan association organization page https://www.wutang.tw/organization.php ; Pachi Tanglang links https://web.archive.org/web/20030412195244/http://www.pachitanglang.com/links/index.htm)

'
				 ,
					 'Colombia: the federation lists Wu Tan Colombia at Pereira under Carlos Alberto Agudelo Criollo, Wu Tan Colombia Antioquia under Fausto Enrique Cogollo Marin, Wu Tan Medellin under Uriel Dario Varela Mejia and the Wu Tan Shaolin Jiao Quan Dao branch at La Estrella under Angel Larry Torres Garcia. Coordinates of Pereira 4.8088, -75.6903; of Medellin 6.2442, -75.5812. Maps: https://www.google.com/maps/search/?api=1&query=4.8088,-75.6903 and https://www.google.com/maps/search/?api=1&query=6.2442,-75.5812 (Sources: Wutan federation member list https://www.wutang.tw/wwkf.php ; Wutan association organization page https://www.wutang.tw/organization.php)

'
				 ,
					 'Caribbean and south: the federation lists Wu Tan Republica Dominicana under Francisco Jose Velasquez Giraldi at Santo Domingo, and the biography of Su Yu-chang records Pachi Tanglang branches in Argentina. Coordinates of Santo Domingo 18.4861, -69.9312. Map: https://www.google.com/maps/search/?api=1&query=18.4861,-69.9312 (Sources: Wutan federation member list; Wutan association organization page https://www.wutang.tw/organization.php ; Wikipedia English, Su Yu-chang https://en.wikipedia.org/wiki/Su_Yu-chang)').
	part addChapter: (LogosChapter new
			 title: 'The schools in the Pacific';
			 text: '# The schools in the Pacific

'
				 ,
					 'Australia: Kevin Walle, sifu of Wu Tan Alaska since 2007, founded Australia Wu Tang at Darwin in 2006, and his disciples maintain the Australia Wu Tan branch there since his return to the United States in 2017. Coordinates of Darwin -12.4634, 130.8456. Map: https://www.google.com/maps/search/?api=1&query=-12.4634,130.8456 (Source: Wu Tan Alaska instructors page http://wutanalaska.com/instructors/)').
	self addPart: part
]

{ #category : 'accessing' }
LogosBook >> characterNamed: aString ifAbsent: absentBlock [
	"Answer the character of the book carrying aString as name, or the answer of absentBlock when nobody carries that name."

	^ self characters detect: [ :each | each name = aString ] ifNone: absentBlock
]

{ #category : 'accessing' }
LogosBook >> characters [

	^ characters
]

{ #category : 'adding' }
LogosBook >> completeWutanContent [
	"Enrich a freshly built Wutan book with the complete English story content: character biographies, the lineage and worldwide school masters, all the dated episodes, the schools of the world and the source register; answer the book itself."

	self enrichWutanSeedCharacters.
	self addWutanLineageCharacters.
	self addWutanSchoolMasters.
	self addWutanEpisodes.
	self addWutanSchoolsPart.
	self addWutanResources.
	^ self
]

{ #category : 'adding' }
LogosBook >> enrichWutanSeedCharacters [
	"Complete the seed characters with their English biographies, the missing styles and the narration of the founding episode, citing the sources of every fact."

	| liShuwen liuYunqiao wutanFounding |
	liShuwen := self characterNamed: 'Li Shuwen' ifAbsent: [ ^ self ].
	liuYunqiao := self characterNamed: 'Liu Yunqiao' ifAbsent: [ ^ self ].
	liShuwen biography: '# Li Shuwen

'
		,
			'Master of Bajiquan and Piguazhan from Cangzhou, in Hebei province; the English encyclopedia entry records a birth year of 1864, while the Chinese entry records 1862, and both give a death date of January 24, 1934. (Sources: Wikipedia English, Li Shuwen https://en.wikipedia.org/wiki/Li_Shuwen ; Wikipedia Chinese, 李書文 https://zh.wikipedia.org/zh-tw/%E6%9D%8E%E4%B9%A6%E6%96%87)

'
		,
		'His mastery of the long spear earned him the nickname of Divine Spear, and his fame as an unbeaten duelist spread across Cangzhou and Tianjin. (Sources: Wikipedia English, Li Shuwen; Wikipedia French, Li Shuwen https://fr.wikipedia.org/wiki/Li_Shuwen)'
		, '

His teaching was famously strict: postures held for long times and the short power of baji before the long arm of pigua. Among his students were Huo Diange, instructor of the guard of the last emperor Puyi, and the young Liu Yunqiao, his last closed-door disciple. (Sources: Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao ; Wikipedia Chinese, 霍殿閣 https://zh.wikipedia.org/zh-tw/%E9%9C%8D%E6%AE%BF%E9%98%81)

'
		,
		'Two death accounts exist: poisoned in an inn at Weixian, Shandong, in the account of the Cangzhou martial annals and of the Liu Yunqiao line, or a natural death by cerebral hemorrhage in June 1934 at Tianjin Xiaozhan in the account of the Li family. (Source: Wikipedia Chinese, 李書文 https://zh.wikipedia.org/zh-tw/%E6%9D%8E%E4%B9%A6%E6%96%87)'.
	liShuwen addStyle: 'Liuhe Daqiang long spear'.
	liuYunqiao biography: '# Liu Yunqiao

'
		,
		'Born in 1909, lunar second moon eighth day, into the scholarly Liu family of Jibeitou, Cangzhou, Hebei; he was a colonel of the Chinese army and a martial artist, closed-door disciple of the Divine Spear Li Shuwen and known during his youth in Shandong as the Little Overlord. (Sources: Wikipedia English, Liu Yunqiao; Taipei Wutan official biography https://www.wutan.tw/character/lui.htm; Spanish Wikipedia, Liu Yunqiao https://es.wikipedia.org/wiki/Liu_Yunqiao)'
		, '

At home in Cangzhou he learned Taizu Changquan and Mizongquan from the family bodyguard Zhang Yaoting from the age of five, and from age seven or eight he trained under Li Shuwen in the household, mastering Bajiquan, Piguazhang and the Liuhe Daqiang spear. (Sources: Wikipedia English, Liu Yunqiao; Wutan Japan history https://www.wutan-japan.com/contents/ryakureki.html)'
		, '

During the 1930s he travelled through Shandong with Li Shuwen, then studied Liuhetanglang with Ding Zicheng and Baguazhang with Gong Baotian, and later served in the anti-Japanese war and the civil war within the nationalist army. (Sources: Wikipedia English, Liu Yunqiao; Wikipedia Chinese, 刘云樵; Wikipedia Italian, Liu Yunqiao https://it.wikipedia.org/wiki/Liu_Yunqiao)'
		, '

He retreated to Taiwan in 1949 with the nationalist government, taught the guard of the Presidential Palace, and in 1971 founded the Wu Tan magazine and the Wu Tan Guoshu Promotion Center, teaching also in twenty or more university guoshu clubs across the island. (Sources: Wikipedia Chinese, 刘云樵; Taipei Wutan official biography; Wu Tan USA history https://web.archive.org/web/20160304103402/http://www.wutanusa.org/intro.htm)'
		, '

He died in Taipei on January 24, 1992 at Cathay General Hospital. His books include Bajiquan (1985) and the Kunwu Jianpu (1990). (Sources: Wikipedia English, Liu Yunqiao; Wikipedia Chinese, 刘云樵)'.
	liuYunqiao addStyle: 'Baguazhang'.
	liuYunqiao addStyle: 'Liuhetanglang'.
	liuYunqiao addStyle: 'Mizongquan'.
	liuYunqiao addStyle: 'Taizu Changquan'.
	liuYunqiao addStyle: 'Kunwu jian sword'.
	liuYunqiao addStyle: 'Liuhe Daqiang long spear'.
	wutanFounding := self episodeTitled: 'Founding of Wutan' ifAbsent: [ nil ].
	wutanFounding ifNil: [ ^ self ].
	wutanFounding narration:
		'In June 1971 the Wu Tan magazine was published for the first time in Taipei, and the training classes attached to it grew into the Wu Tan Guoshu Promotion Center: the opening of the teaching of Bajiquan, Piguazhang and Baguazhang to the civilian public of Taiwan, and of the magazine that documents the tradition. The association records July 15, 1971 as the founding of the organization. (Sources: Taipei Wutan official biography https://www.wutan.tw/character/lui.htm ; Wutan association organization table https://www.wutang.tw/organization.php ; Wikipedia English, Liu Yunqiao https://en.wikipedia.org/wiki/Liu_Yunqiao)'.
	^ self
]

{ #category : 'accessing' }
LogosBook >> ensureRootFolder [
	"Give the book the folder it persists into: when there is none, a deterministic folder below the default books folder is created, so panel saves always reach disk."

	rootFolder := rootFolder ifNil: [
			              (LogosBook defaultBooksFolder / (LogosStore slugFor: self title))
				              ensureCreateDirectory;
				              yourself ]
]

{ #category : 'accessing' }
LogosBook >> episodeTitled: aString ifAbsent: absentBlock [
	"Answer the episode of the book titled aString, or the answer of absentBlock when no episode carries that title."

	^ self episodes detect: [ :each | each title = aString ] ifNone: absentBlock
]

{ #category : 'accessing' }
LogosBook >> episodes [

	^ episodes
]

{ #category : 'exporting' }
LogosBook >> includedChaptersOf: aLogosPart [
	"Answer the chapters of aLogosPart marked for export, in order." 
	^ aLogosPart chapters select: [ :eachChapter | eachChapter includeForExport ]
]

{ #category : 'exporting' }
LogosBook >> includedParts [
	"Answer the parts marked for export, in order." 
	^ self parts select: [ :eachPart | eachPart includeForExport ]
]

{ #category : 'initialization' }
LogosBook >> initialize [

	super initialize.
	title := 'Sin título'.
	parts := OrderedCollection new.
	characters := OrderedCollection new.
	episodes := OrderedCollection new.
	resources := OrderedCollection new
]

{ #category : 'accessing' }
LogosBook >> parts [

	^ parts
]

{ #category : 'accessing' }
LogosBook >> resources [

	^ resources
]

{ #category : 'accessing' }
LogosBook >> rootFolder [
	"Answer the folder the book was saved to or loaded from, or nil when the book is not persisted yet."

	^ rootFolder

]

{ #category : 'accessing' }
LogosBook >> rootFolder: aFileReference [
	rootFolder := aFileReference

]

{ #category : 'saving' }
LogosBook >> saveChapter: aLogosChapter [
	"Persist one chapter (and its part tree); an in-memory book first takes its default folder so nothing is silently dropped."

	self ensureRootFolder.
	(LogosStore on: self) saveChapter: aLogosChapter
]

{ #category : 'saving' }
LogosBook >> saveCharacter: aLogosCharacter [
	"Persist one character (and update its folder); an in-memory book first takes its default folder so nothing is silently dropped."

	self ensureRootFolder.
	(LogosStore on: self) saveCharacter: aLogosCharacter
]

{ #category : 'saving' }
LogosBook >> saveEpisode: aLogosEpisode [
	"Persist one episode (and update its folder); an in-memory book first takes its default folder so nothing is silently dropped."

	self ensureRootFolder.
	(LogosStore on: self) saveEpisode: aLogosEpisode
]

{ #category : 'saving' }
LogosBook >> saveTo: aFileReference [
	"Write the complete book tree below aFileReference and remember it as my root folder."

	rootFolder := aFileReference.
	(LogosStore on: self) saveBook

]

{ #category : 'tree' }
LogosBook >> treeChildren [

	^ parts
]
