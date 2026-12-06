"
I am a research source for the Logos model: a name, the quoted material, my notes about it and the FileReference pointing to the source file.
"
Class {
	#name : 'LogosResource',
	#superclass : 'Object',
	#instVars : [
		'name',
		'quote',
		'notes',
		'sourceReference'
	],
	#category : 'Logos-Model',
	#package : 'Logos',
	#tag : 'Model'
}

{ #category : 'initialization' }
LogosResource >> initialize [

	super initialize.
	name := ''.
	quote := ''.
	notes := ''.
	sourceReference := nil
]

{ #category : 'accessing' }
LogosResource >> name [

	^ name
]

{ #category : 'accessing' }
LogosResource >> name: aString [

	name := aString
]

{ #category : 'accessing' }
LogosResource >> notes [

	^ notes
]

{ #category : 'accessing' }
LogosResource >> notes: aString [

	notes := aString
]

{ #category : 'printing' }
LogosResource >> printOn: aStream [

	aStream nextPutAll: name
]

{ #category : 'accessing' }
LogosResource >> quote [

	^ quote
]

{ #category : 'accessing' }
LogosResource >> quote: aString [

	quote := aString
]

{ #category : 'accessing' }
LogosResource >> sourceReference [

	^ sourceReference
]

{ #category : 'accessing' }
LogosResource >> sourceReference: aFileReference [

	sourceReference := aFileReference
]
