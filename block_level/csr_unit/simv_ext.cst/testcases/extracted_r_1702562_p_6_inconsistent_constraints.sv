class c_1702562_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702562_6;
    c_1702562_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z11zx11xz111z00xz11111z01x0x1101xxzzxxxxzzzzzxxzzxzzxxzzxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
