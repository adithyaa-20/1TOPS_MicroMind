class c_1703372_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h7;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703372_6;
    c_1703372_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "101zx0z0x1xz101x01010zz1011zzxxzzxzzzxzxxxzzzzzzxzxxxzzzxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
