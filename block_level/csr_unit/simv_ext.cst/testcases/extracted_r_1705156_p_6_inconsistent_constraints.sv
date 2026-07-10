class c_1705156_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hc;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705156_6;
    c_1705156_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xxx1xxz11x1x1xx10x01z011111xz00xzxxxzxxzxxxxxxxxzzzxxxxzxzzzzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
