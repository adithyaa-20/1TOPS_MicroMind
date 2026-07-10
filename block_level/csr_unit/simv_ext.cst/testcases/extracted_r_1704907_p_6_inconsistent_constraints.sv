class c_1704907_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'hf;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1704907_6;
    c_1704907_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx111110x00101z10x1z1z1xzxxx00z1zxzxzxxzzzxxxxxzxzxxxzzxxxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
