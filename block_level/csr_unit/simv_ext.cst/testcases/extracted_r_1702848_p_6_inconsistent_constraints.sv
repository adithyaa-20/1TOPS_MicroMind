class c_1702848_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702848_6;
    c_1702848_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1x101011x1x0x1x111000x000x0x0xzzzxzxxxxxzxxxxxzzzxxxzzxzzxzzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
