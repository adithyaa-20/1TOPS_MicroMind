class c_1702173_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702173_6;
    c_1702173_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z1zz001xxxxz100zxx0x11x0xz100z00zxxxzxxxxzzzzzxxzzxxzzxxzxxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
