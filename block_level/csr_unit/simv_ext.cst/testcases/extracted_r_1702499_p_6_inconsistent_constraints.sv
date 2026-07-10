class c_1702499_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h4;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702499_6;
    c_1702499_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zzzxx0010z1z1zxxzxxzx01zz01z01zxzzxxxzxxxxxzzxzxxxxzxxzxxzzzzzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
