class c_1701952_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h2;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701952_6;
    c_1701952_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "xx11zx00z10xxxz0zzzxz0zxxx10zz1xxxzzxxxxzzxxxxxzzzzxzzxxxxzzxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
