class c_1700745_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h10;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700745_6;
    c_1700745_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z1xx10zxzxx1zx100zx10x0x1z000x1xzzxxzzxxxzxzxzzxxxxzzzxxxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
