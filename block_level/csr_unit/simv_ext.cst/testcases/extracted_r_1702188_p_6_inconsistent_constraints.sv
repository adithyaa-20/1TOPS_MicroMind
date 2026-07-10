class c_1702188_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702188_6;
    c_1702188_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "011z0zxx11zz00xxxxx11zxzz1x1x0z1xzxzxzzzzzzxxzxxzzxxxzxzzxzzzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
