class c_1701883_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h3;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701883_6;
    c_1701883_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "0001xx111zx1xxz01xx1zxx1z1101100xxxzzxxxzzxxxzxxzxxxxzxxzxzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
