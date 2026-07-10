class c_1705016_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h8;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705016_6;
    c_1705016_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x111011zxx10x0zx11z0zxzx1x00zxxxxxxxxxzxxzxzxzzxzzxxxzzzzxzxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
