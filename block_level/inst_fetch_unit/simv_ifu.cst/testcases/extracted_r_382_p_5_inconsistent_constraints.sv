class c_382_5;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:256)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_382_5;
    c_382_5 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "1zxzxx0z10xz1xxzzx0zx1zzzx1xzx00xzzzxxxxzxxzxzxzxzxxzzxzzzxzzzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
