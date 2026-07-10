class c_1705081_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705081_6;
    c_1705081_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x10z0000x0x010x11xxx01x01xxxz0xxzxzzxzzxxxzzzzxzzxxxxzzxxzzxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
