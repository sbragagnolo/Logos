"
I am a part of a Logos book: a titled group of chapters. I answer my chapters in treeChildren; activating me does nothing, only chapters notify the book view.
"
Class {
	#name : 'LogosPart',
	#superclass : 'Object',
	#instVars : [
		'title',
		'chapters'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'activation' }
LogosPart >> activateOn: aLogosBookView [
	"Activating a part does nothing: only the chapters notify the book view."

	^ self
]

{ #category : 'adding' }
LogosPart >> addChapter: aLogosChapter [

	chapters add: aLogosChapter
]

{ #category : 'accessing' }
LogosPart >> chapters [

	^ chapters
]

{ #category : 'initialization' }
LogosPart >> initialize [

	super initialize.
	title := ''.
	chapters := OrderedCollection new
]

{ #category : 'accessing' }
LogosPart >> title [

	^ title
]

{ #category : 'accessing' }
LogosPart >> title: aString [

	title := aString
]

{ #category : 'tree' }
LogosPart >> treeChildren [

	^ chapters
]
