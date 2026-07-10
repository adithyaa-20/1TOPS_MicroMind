class c_1700793_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700793_6;
    c_1700793_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xxx0z1z00x11111zx100x00z00z0xxxxzxzxxxxxxxxxxxzzxzzxzzxzzxxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
