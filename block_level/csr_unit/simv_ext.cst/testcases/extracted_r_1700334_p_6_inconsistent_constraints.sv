class c_1700334_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700334_6;
    c_1700334_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01zz0011100101x1xz1zzxzz1z1xzzx0zzzxxzxxzxzxzxzxzxxzzzzxzzxzzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
