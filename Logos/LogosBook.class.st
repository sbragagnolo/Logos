"
I am the root of the Logos book model: a book has a title and holds its parts, characters, episodes and resources. I answer the parts in treeChildren so the tree view of the book browser can display me. I also provide the Wutan seed through newWutan.
"
Class {
	#name : 'LogosBook',
	#superclass : 'Object',
	#instVars : [
		'title',
		'parts',
		'characters',
		'episodes',
		'resources'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'instance creation' }
LogosBook class >> newWutan [
	"Answer the seed book for the Wutan history project, preloaded with the lineage part, its two chapters, the Li Shuwen and Liu Yunqiao character sheets and the founding episode."

	| book episode liShuwen liuYunqiao part |
	book := self titled: 'Wutan, la escuela de kungfu taiwanesa'.
	part := LogosPart new title: 'Primera parte: orígenes y linaje'.
	part addChapter: (LogosChapter new title: 'La fundación de Wutan').
	part addChapter: (LogosChapter new title: 'Li Shuwen, el lanza divina').
	book addPart: part.
	liShuwen := LogosCharacter named: 'Li Shuwen'.
	liShuwen
		birthDate: '1862';
		birthPlace: 'Cangzhou';
		deathDate: '1934';
		addStyle: 'Bajiquan';
		addStyle: 'Piquaquan'.
	liuYunqiao := LogosCharacter named: 'Liu Yunqiao'.
	liuYunqiao
		birthDate: '1909';
		birthPlace: 'Cangzhou';
		deathDate: '1992';
		addStyle: 'Bajiquan';
		addStyle: 'Piquaquan'.
	liuYunqiao knowsMaster: liShuwen.
	book addCharacter: liShuwen.
	book addCharacter: liuYunqiao.
	episode := LogosEpisode titled: 'Fundación de Wutan'.
	episode
		date: '1969';
		place: 'Taichung, Taiwán';
		addParticipant: liuYunqiao.
	book addEpisode: episode.
	^ book
]

{ #category : 'instance creation' }
LogosBook class >> titled: aString [

	^ self new
		  title: aString;
		  yourself
]

{ #category : 'adding' }
LogosBook >> addCharacter: aLogosCharacter [

	characters add: aLogosCharacter
]

{ #category : 'adding' }
LogosBook >> addEpisode: aLogosEpisode [

	episodes add: aLogosEpisode
]

{ #category : 'adding' }
LogosBook >> addPart: aLogosPart [

	parts add: aLogosPart
]

{ #category : 'adding' }
LogosBook >> addResource: aLogosResource [

	resources add: aLogosResource
]

{ #category : 'accessing' }
LogosBook >> characters [

	^ characters
]

{ #category : 'accessing' }
LogosBook >> episodes [

	^ episodes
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
LogosBook >> title [

	^ title
]

{ #category : 'accessing' }
LogosBook >> title: aString [

	title := aString
]

{ #category : 'tree' }
LogosBook >> treeChildren [

	^ parts
]
