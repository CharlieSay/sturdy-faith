import Foundation
import Testing
@testable import Study

@Suite("Course")
struct CourseTests {
    let course = StudyCourse.booksOfTheBible

    @Test func booksOfTheBibleHas62Lessons() {
        #expect(course.title == "Books of the Bible")
        #expect(course.lessons == 1...62)
        #expect(course.lessonCount == 62)
        #expect(course.url.absoluteString == "https://my.theosu.ca/programs/books-of-the-bible")
    }

    @Test(arguments: [1, 30, 62])
    func everyLessonOpensTheCoursePage(lesson: Int) {
        #expect(course.url(forLesson: lesson) == course.url)
    }

    @Test(arguments: [0, -1, 63])
    func lessonsOutsideTheCourseHaveNoURL(lesson: Int) {
        #expect(course.url(forLesson: lesson) == nil)
    }

    @Test(arguments: [
        (Set<Int>(), Optional(1)),
        (Set([1, 2, 3]), Optional(4)),
        (Set([2, 3]), Optional(1)),
        (Set([1, 2, 4]), Optional(3)),
        (Set(1...61), Optional(62)),
        (Set(1...62), nil),
        (Set([0, -1, 63]), Optional(1)),
    ])
    func nextLessonIsTheLowestUnticked(ticked: Set<Int>, expected: Int?) {
        #expect(course.nextLesson(ticked: ticked) == expected)
    }

    @Test(arguments: [
        (Set<Int>(), 0),
        (Set([1, 2, 3]), 3),
        (Set([0, 1, 63, 99]), 1),
        (Set(1...62), 62),
    ])
    func tickedCountIgnoresNumbersOutsideTheCourse(ticked: Set<Int>, expected: Int) {
        #expect(course.tickedCount(ticked) == expected)
    }
}
