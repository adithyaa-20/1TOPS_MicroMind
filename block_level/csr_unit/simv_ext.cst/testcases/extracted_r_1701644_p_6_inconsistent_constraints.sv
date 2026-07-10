class c_1701644_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h9;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701644_6;
    c_1701644_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "10z0x1x0xz1x1010z1x01xxzxzx1111xxxzxxxxxxzxzzxxxzxzxxzxxxxxxxxxx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
