class c_1702090_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h6;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702090_6;
    c_1702090_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxxz1100zxz00zxx000100z10zxx00zzzxzxzxzxxxzzxxzzxzzxxxzzzxzzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
