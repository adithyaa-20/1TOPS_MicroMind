class c_1701319_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701319_6;
    c_1701319_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1z0zx0xz111z0z1xzzz01z10x11z0xzzzzxxxzxxzxxzzxxxxxzzxxzxxxzxzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
