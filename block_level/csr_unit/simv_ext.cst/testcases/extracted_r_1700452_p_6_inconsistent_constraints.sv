class c_1700452_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1e;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1700452_6;
    c_1700452_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx010z1000zzxzzzx100z0zz11xz00z1zzzxxxzzxzxzzzzxzzzzzxzzzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
