class c_1700732_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700732_6;
    c_1700732_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00x10100xxz1x01z0zz0x0xxxxx1110zxxzxzzzzxzzxxzxzxzxxxzxzzxzzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
