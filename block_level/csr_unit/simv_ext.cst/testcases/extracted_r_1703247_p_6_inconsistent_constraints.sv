class c_1703247_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1b;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703247_6;
    c_1703247_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zz11001zx1zx0z1zz0xxx0xx101x01z1xxxzxxzxxzxzzzzxzzxxzxxzzxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
