class c_1702392_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702392_6;
    c_1702392_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x10z00zx1xx0x0x1x10x1xxz01x0zzzxzzzzxxxzzxzzzxxxxzzxxxzzxzxzzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
