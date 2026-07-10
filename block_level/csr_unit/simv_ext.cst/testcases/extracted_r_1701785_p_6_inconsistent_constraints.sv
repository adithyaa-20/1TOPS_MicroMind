class c_1701785_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1a;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701785_6;
    c_1701785_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1000x1xz1011000x1z010z010x01z0xxzxxxxzzxzzzxzxxzxxzxxxzxxzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
