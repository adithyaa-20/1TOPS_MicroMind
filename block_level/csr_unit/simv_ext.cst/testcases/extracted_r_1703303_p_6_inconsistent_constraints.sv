class c_1703303_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h14;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1703303_6;
    c_1703303_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1xxx0x01101z1xz0x0zz111zz101z10xxxzzxxzzzxzzxxxxxzzxzxxzxxxxzzzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
