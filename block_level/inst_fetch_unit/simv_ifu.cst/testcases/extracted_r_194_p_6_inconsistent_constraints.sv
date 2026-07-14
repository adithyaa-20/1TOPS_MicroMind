class c_194_6;
    bit[0:0] ctrl_only = 1'h0;

    constraint WITH_CONSTRAINT_this    // (constraint_mode = ON) (InstructionFetchUnit_seq.sv:418)
    {
       (ctrl_only == 1'h1);
    }
endclass

program p_194_6;
    c_194_6 obj;
    string randState;

    initial
        begin
            obj = new;
            randState = "x1z0z110zzzx1111xx0xz10xx01x101xxxxxxxxxxxxzzzxzxzxxzzzxzzzzxzxz";
            obj.set_randstate(randState);
            obj.randomize();
        end
endprogram
