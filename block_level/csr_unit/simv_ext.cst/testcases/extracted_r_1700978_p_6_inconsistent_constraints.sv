class c_1700978_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700978_6;
    c_1700978_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zx0010zz0zz000xz10zzz0xx10x10zxzxxzzxxzxzzxzxxxzxxxxxxzxzxxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
