class c_1702219_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702219_6;
    c_1702219_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01zzxzz0zx1z1xxzz00zxzx0011zxzzxzxxzzxxzxzxzzxxxxxxzzxzzxxzxxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
