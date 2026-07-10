class c_1701898_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701898_6;
    c_1701898_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z01101xx01xx01z1101xxx1x1x0x1000xzxxzxxxxxzzzxxzxxxzxzxxzzxxxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
