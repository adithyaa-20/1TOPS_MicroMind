class c_1701946_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701946_6;
    c_1701946_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01z100xz100z00zx0xxzz01110zx0x1xxxzxxxxxxxzzxzzxzxzzxxzzzxxxzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
