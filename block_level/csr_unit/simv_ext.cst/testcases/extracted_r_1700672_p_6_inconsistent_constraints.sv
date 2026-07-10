class c_1700672_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700672_6;
    c_1700672_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "010xx1x1xx0zzxxz1z10110z101zzzzxzxxxzzzxxxxzxzzxzxzzzzzxxxzxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
