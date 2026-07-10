class c_1704954_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704954_6;
    c_1704954_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z00zz1x010011zxzzx10x1z00x0x1011xzxzzxzxzzxxxzzzxxzzxxzzzzxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
