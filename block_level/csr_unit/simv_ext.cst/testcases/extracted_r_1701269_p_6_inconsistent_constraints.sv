class c_1701269_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1c;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701269_6;
    c_1701269_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xx0zz11z10zz010x10z1zzxzxxx0zz0xxxzzxxzzzzzzzzzzxzzxzzzzxzxxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
