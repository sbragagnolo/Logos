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
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'instance creation' }
LogosBook class >> loadFrom: aRootFolder [
	                                                                                     "Answer a new LogosBook rebuilt from the folder tree below aRootFolder."

	                                                                                     ^ LogosStore readBookFrom: aRootFolder
]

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
	                                                                                     "Persist one chapter (and its part tree) when the book has a root folder; do nothing otherwise so in-memory books stay usable."

	                                                                                     rootFolder isNil ifTrue: [ ^ self ].
	                                                                                     (LogosStore on: self) saveChapter:
		                                                                                     aLogosChapter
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
