class c_1702770_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'he;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702770_6;
    c_1702770_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x01101zxz1011z0zx001xxz0z0101x1zxxzzzxxzzzzzxzxzzxxxzzzxzxzxzxzz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
