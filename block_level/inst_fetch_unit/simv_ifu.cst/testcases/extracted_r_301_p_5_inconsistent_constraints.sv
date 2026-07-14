class c_301_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_301_5;
    c_301_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "z0zz1zx0x001z001x0111x0z1z10zxz0xxzzzzzzxxzzzxxzzzzzzzzxzxxxxxzx";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
