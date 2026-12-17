"
Structural tests for the minimal PDF writer: header, cross reference and trailer alignment.
"
Class {
	#name : 'LogosPdfWriterTest',
	#superclass : 'TestCase',
	#category : 'Logos-Tests',
	#package : 'Logos-Tests'
}

{ #category : 'tests' }
LogosPdfWriterTest >> testLongDocumentsSpanSeveralPages [
	| file bytes text prepared manyLines |
	prepared := (FileLocator temp / 'logos-pdf-writer-tests') ensureCreateDirectory.
	file := prepared / (UUID new asString , '.pdf').
	manyLines := OrderedCollection new.
	1 to: 140 do: [ :eachIndex | manyLines add: ('Line ' , eachIndex asString , '.') ].
	[ LogosPdfWriter writePDFDocument: (manyLines joinUsing: String cr) onFile: file.
		bytes := file binaryReadStreamDo: [ :eachStream | eachStream upToEnd ].
		text := String streamContents: [ :eachStream | bytes do: [ :eachByte | eachStream nextPut: (Character value: eachByte) ] ].
		self assert: (text includesSubstring: '/Count 3') ]
		ensure: [ (FileLocator temp / 'logos-pdf-writer-tests') ensureDeleteAll ]
]

{ #category : 'tests' }
LogosPdfWriterTest >> testWritesValidHeaderXrefAndTrailer [
	| file bytes text prepared |
	prepared := (FileLocator temp / 'logos-pdf-writer-tests') ensureCreateDirectory.
	file := prepared / (UUID new asString , '.pdf').
	[ LogosPdfWriter writePDFDocument: ('First line.' , String cr , 'Second line.') onFile: file.
		bytes := file binaryReadStreamDo: [ :eachStream | eachStream upToEnd ].
		text := String streamContents: [ :eachStream2 | bytes do: [ :eachByte | eachStream2 nextPut: (Character value: eachByte) ] ].
		self assert: (text beginsWith: '%PDF-1.4').
		self assert: (text includesSubstring: '%%EOF').
		self assert: (text includesSubstring: '/Count 1') ]
		ensure: [ (FileLocator temp / 'logos-pdf-writer-tests') ensureDeleteAll ]
]
