import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { QueryClient, QueryClientProvider } from '@tanstack/react-query';
import { useState, useEffect, createContext, useContext } from 'react';
import { supabase } from './lib/supabase/client';
import './App.css';

// Create Auth Context
const AuthContext = createContext();

export function useAuth() {
  return useContext(AuthContext);
}

// Create Auth Provider
function AuthProvider({ children }) {
  const [user, setUser] = useState(null);
  const [loading, setLoading] = useState(true);

  useEffect(() => {
    // For demo purposes, simulate successful login with demo credentials
    setUser({
      id: 'demo-user-id',
      email: 'admin@example.com',
      name: 'مدير النظام',
      role: 'admin'
    });
    setLoading(false);
  }, []);

  // Login function
  const login = async (email, password) => {
    try {
      // For demo purposes, simulate successful login with demo credentials
      if (email === 'admin@example.com' && password === 'password123') {
        setUser({
          id: 'demo-user-id',
          email: 'admin@example.com',
          name: 'مدير النظام',
          role: 'admin'
        });
        return { success: true };
      }
      
      return { success: false, error: { message: 'بيانات الاعتماد غير صحيحة' } };
    } catch (error) {
      console.error('Login error:', error.message);
      return { success: false, error };
    }
  };

  // Logout function
  const logout = async () => {
    try {
      setUser(null);
    } catch (error) {
      console.error('Logout error:', error.message);
    }
  };

  const value = {
    user,
    loading,
    login,
    logout,
    isAdmin: user?.role === 'admin',
    isManager: user?.role === 'manager' || user?.role === 'admin',
  };

  return (
    <AuthContext.Provider value={value}>
      {children}
    </AuthContext.Provider>
  );
}

// Protected Route Component
function ProtectedRoute({ children, requireAdmin = false }) {
  const { user, loading, isAdmin } = useAuth();

  if (loading) {
    return (
      <div className="min-h-screen flex items-center justify-center">
        <div className="animate-spin rounded-full h-12 w-12 border-b-2 border-primary"></div>
      </div>
    );
  }

  if (!user) {
    return <Navigate to="/login" replace />;
  }

  if (requireAdmin && !isAdmin) {
    return <Navigate to="/" replace />;
  }

  return children;
}

// Login Component
function Login() {
  const [email, setEmail] = useState('');
  const [password, setPassword] = useState('');
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const { login } = useAuth();
  const navigate = useNavigate();

  const handleSubmit = async (e) => {
    e.preventDefault();
    setLoading(true);
    setError('');
    
    try {
      const { success, error } = await login(email, password);
      if (success) {
        navigate('/');
      } else if (error) {
        setError(error.message || 'حدث خطأ أثناء تسجيل الدخول');
      }
    } finally {
      setLoading(false);
    }
  };

  return (
    <div className="min-h-screen flex items-center justify-center bg-gradient-to-br from-primary/10 to-background" dir="rtl">
      <div className="w-full max-w-md p-8 space-y-8 bg-background/80 backdrop-blur-md rounded-xl shadow-lg">
        <div className="text-center">
          <h1 className="text-2xl font-bold">روائس للخدمات اللوجستية</h1>
          <p className="text-muted-foreground mt-2">نظام إدارة المناديب والمركبات</p>
        </div>
        
        {error && (
          <div className="bg-red-50 border border-red-200 text-red-700 px-4 py-3 rounded-md">
            {error}
          </div>
        )}
        
        <form onSubmit={handleSubmit} className="space-y-6">
          <div className="space-y-2">
            <label htmlFor="email" className="text-sm font-medium">
              البريد الإلكتروني
            </label>
            <input
              id="email"
              type="email"
              value={email}
              onChange={(e) => setEmail(e.target.value)}
              placeholder="أدخل البريد الإلكتروني"
              required
              className="w-full p-2 border border-gray-300 rounded-md text-right"
              dir="ltr"
            />
          </div>
          
          <div className="space-y-2">
            <label htmlFor="password" className="text-sm font-medium">
              كلمة المرور
            </label>
            <input
              id="password"
              type="password"
              value={password}
              onChange={(e) => setPassword(e.target.value)}
              placeholder="أدخل كلمة المرور"
              required
              className="w-full p-2 border border-gray-300 rounded-md text-right"
              dir="ltr"
            />
          </div>
          
          <button
            type="submit"
            className="w-full py-2 px-4 bg-blue-600 hover:bg-blue-700 text-white font-medium rounded-md"
            disabled={loading}
          >
            {loading ? "جاري تسجيل الدخول..." : "تسجيل الدخول"}
          </button>
        </form>
        
        <div className="text-center text-sm text-muted-foreground">
          <p>للدخول التجريبي استخدم:</p>
          <p>البريد: admin@example.com</p>
          <p>كلمة المرور: password123</p>
        </div>
      </div>
    </div>
  );
}

// Dashboard Component
function Dashboard() {
  return (
    <div className="min-h-screen flex items-center justify-center bg-gray-50">
      <div className="text-center">
        <h1 className="text-3xl font-bold">مرحباً بك في نظام إدارة المناديب والمركبات</h1>
        <p className="mt-4 text-lg">تم إنشاء المشروع بنجاح!</p>
      </div>
    </div>
  );
}

// Create a client
const queryClient = new QueryClient({
  defaultOptions: {
    queries: {
      refetchOnWindowFocus: false,
      retry: 1,
      staleTime: 5 * 60 * 1000, // 5 minutes
    },
  },
});

function App() {
  return (
    <QueryClientProvider client={queryClient}>
      <AuthProvider>
        <Router>
          <Routes>
            <Route path="/login" element={<Login />} />
            <Route path="/" element={
              <ProtectedRoute>
                <Dashboard />
              </ProtectedRoute>
            } />
            <Route path="*" element={<Navigate to="/" replace />} />
          </Routes>
        </Router>
      </AuthProvider>
    </QueryClientProvider>
  );
}

export default App;
