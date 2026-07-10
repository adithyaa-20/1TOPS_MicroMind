class c_1702662_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702662_6;
    c_1702662_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00z1xzzx11x01z100x00z1x0000x0z11zxxzxxzxxzxxxzxzxzxzxzxxzzxzxzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
