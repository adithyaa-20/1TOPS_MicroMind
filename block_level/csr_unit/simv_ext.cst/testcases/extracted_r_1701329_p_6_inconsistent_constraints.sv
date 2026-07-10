class c_1701329_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701329_6;
    c_1701329_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0xxxx1zx1xx1zzx010011xz01zxxzz01zxxxxxzxzzxzxxzxzxzzxxzxzzxxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
