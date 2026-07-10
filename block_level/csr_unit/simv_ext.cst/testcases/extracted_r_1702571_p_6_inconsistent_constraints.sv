class c_1702571_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hd;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702571_6;
    c_1702571_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11xzx0x10010z110z0xxzzzxxxz001xxzzxzxxzxzzxzxxzzxzxxxxxxxxzxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
