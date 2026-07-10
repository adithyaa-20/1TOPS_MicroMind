class c_1701117_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701117_6;
    c_1701117_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x0xxxz0x10zx1zzz11000xzz1zx1xxzzzxxzxzzxzzxzxzzxzxzxxzzzzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
