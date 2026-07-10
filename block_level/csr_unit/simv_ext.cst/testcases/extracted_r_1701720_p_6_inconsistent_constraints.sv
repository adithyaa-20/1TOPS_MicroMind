class c_1701720_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h16;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701720_6;
    c_1701720_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "00xx11zxzz010111x0zz00z0xz0z0z11xzxxxzzzxzzxxxzzxxzzxzzxxxxzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
