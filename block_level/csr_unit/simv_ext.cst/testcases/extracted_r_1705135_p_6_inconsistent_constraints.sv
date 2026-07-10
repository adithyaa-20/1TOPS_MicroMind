class c_1705135_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705135_6;
    c_1705135_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01z010zz11x100xxxz11z0zx11x0x0zxzzzxxxxzxxzxxxxxxxxzzxzxzzxzxzxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
