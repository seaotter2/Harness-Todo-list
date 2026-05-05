import { useState, FormEvent } from 'react';

interface TodoInputProps {
  onAdd: (text: string) => void;
}

/**
 * 할일 입력 컴포넌트
 */
export function TodoInput({ onAdd }: TodoInputProps) {
  const [input, setInput] = useState('');

  const handleSubmit = (e: FormEvent) => {
    e.preventDefault();
    if (input.trim()) {
      onAdd(input);
      setInput('');
    }
  };

  return (
    <form onSubmit={handleSubmit} className="mb-6">
      <div className="relative">
        <input
          type="text"
          value={input}
          onChange={(e) => setInput(e.target.value)}
          placeholder="새로운 할일을 입력하세요..."
          className="w-full px-5 py-4 text-base bg-white border border-macos-border rounded-macos-lg
                     focus:outline-none focus:ring-2 focus:ring-macos-blue-light focus:border-transparent
                     transition-all duration-200 placeholder:text-macos-text-secondary
                     shadow-macos-sm hover:shadow-macos-md"
          aria-label="새 할일 입력"
        />
        <button
          type="submit"
          disabled={!input.trim()}
          className="absolute right-2 top-1/2 -translate-y-1/2 px-5 py-2
                     bg-macos-blue text-white rounded-lg font-medium
                     hover:bg-macos-blue-dark active:scale-95
                     disabled:opacity-40 disabled:cursor-not-allowed disabled:hover:bg-macos-blue
                     transition-all duration-200"
          aria-label="할일 추가"
        >
          추가
        </button>
      </div>
    </form>
  );
}
