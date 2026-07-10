class c_1701161_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h11;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701161_6;
    c_1701161_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0x10z100x0x10z110zxxzx0z01z0x111xzxxxxzzxxxzxxxzxxzxzxzxzxzzzxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
