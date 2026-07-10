class c_1701662_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h12;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701662_6;
    c_1701662_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0zz000x00zxxz0z1x00101xzz0xx0xx0xxzzxxxxxxxzzzzzzxzxxzxzxzxxzxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
