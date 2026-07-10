class c_1704692_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'ha;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704692_6;
    c_1704692_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x0x10000z00x1zz11x0zz0x010011z00zxzzzxxxzxzxxxzzxzxzxzzxzxxzzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
