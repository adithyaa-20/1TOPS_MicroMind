class c_1700646_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700646_6;
    c_1700646_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x01xzxz1x0zz00zzxzz100xx001z111zzzxxxzzzxzxzxzzxxzzxxxzzzxxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
