class c_1701561_6;
    bit[4:0] zimm = 5'h0;
    bit[4:0] zimm_val = 5'h1f;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (CsrUnit_seq.sv:898)
    {
       (zimm == zimm_val);
    }
endclass

program p_1701561_6;
    c_1701561_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "01xz0z10100xz1xz1xz0xxx1x10xxxz1xxxxxxxxzxxxzxxxzzxxzxzxxxzxzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
