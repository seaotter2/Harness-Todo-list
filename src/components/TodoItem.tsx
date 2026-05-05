import type { Todo } from '../types/todo';

interface TodoItemProps {
  todo: Todo;
  onToggle: (id: string) => void;
  onDelete: (id: string) => void;
}

/**
 * 개별 할일 아이템 컴포넌트
 */
export function TodoItem({ todo, onToggle, onDelete }: TodoItemProps) {
  return (
    <div
      className="group flex items-center gap-3 px-4 py-3 bg-white border border-macos-border
                 rounded-macos hover:shadow-macos-md transition-all duration-200
                 animate-slide-up"
    >
      {/* 체크박스 */}
      <button
        onClick={() => onToggle(todo.id)}
        className="flex-shrink-0 w-5 h-5 rounded-full border-2 border-macos-gray-300
                   flex items-center justify-center hover:border-macos-blue-light
                   transition-all duration-200 focus:outline-none focus:ring-2
                   focus:ring-macos-blue-light focus:ring-offset-2"
        aria-label={todo.completed ? '미완료로 표시' : '완료로 표시'}
      >
        {todo.completed && (
          <svg
            className="w-3 h-3 text-macos-blue-light"
            fill="currentColor"
            viewBox="0 0 20 20"
          >
            <path
              fillRule="evenodd"
              d="M16.707 5.293a1 1 0 010 1.414l-8 8a1 1 0 01-1.414 0l-4-4a1 1 0 011.414-1.414L8 12.586l7.293-7.293a1 1 0 011.414 0z"
              clipRule="evenodd"
            />
          </svg>
        )}
      </button>

      {/* 할일 텍스트 */}
      <span
        className={`flex-1 text-base transition-all duration-200 ${
          todo.completed
            ? 'text-macos-text-secondary line-through'
            : 'text-macos-text-primary'
        }`}
      >
        {todo.text}
      </span>

      {/* 삭제 버튼 */}
      <button
        onClick={() => onDelete(todo.id)}
        className="flex-shrink-0 opacity-0 group-hover:opacity-100 w-7 h-7
                   flex items-center justify-center rounded-lg
                   hover:bg-red-50 text-red-500 transition-all duration-200
                   focus:opacity-100 focus:outline-none focus:ring-2
                   focus:ring-red-500 focus:ring-offset-2"
        aria-label="할일 삭제"
      >
        <svg className="w-5 h-5" fill="none" stroke="currentColor" viewBox="0 0 24 24">
          <path
            strokeLinecap="round"
            strokeLinejoin="round"
            strokeWidth={2}
            d="M6 18L18 6M6 6l12 12"
          />
        </svg>
      </button>
    </div>
  );
}
