class c_1702422_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h18;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1702422_6;
    c_1702422_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10x0z1x01x1z010x00011x1x0z00101xzzzxxxzzxxxzxzxzxzxzzxzxxzxzxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
