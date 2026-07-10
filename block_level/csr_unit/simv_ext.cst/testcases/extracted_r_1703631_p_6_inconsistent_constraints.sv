class c_1703631_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703631_6;
    c_1703631_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxx0x1zxzxxx10z000zzxx110zz1xx0xzzzzxxxzzzxxxxxzxxxxzzzxzzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
