class c_1705013_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1705013_6;
    c_1705013_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "zxx0111010xz1xzz0zx11z1x110zx11xzzzzxzxzxzxxxxxxxxzzzxxzxxxzxxxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
